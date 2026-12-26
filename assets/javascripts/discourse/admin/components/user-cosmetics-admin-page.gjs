import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";
import UserCosmeticsDeleteItemModal from "./modal/user-cosmetics-delete-item.gjs";
import UserCosmeticsAdminForm from "./user-cosmetics-admin-form.gjs";

const KINDS = [
  "avatar_frame",
  "nameplate",
  "card_decoration",
  "profile_effect",
];

export default class UserCosmeticsAdminPage extends Component {
  @service modal;

  @tracked items = (this.args.model?.items ?? []).map((item) =>
    this.decorateItem(item)
  );

  @tracked activeKind = KINDS[0];
  @tracked editingItem = null;
  @tracked isNew = false;
  groups = this.args.model?.groups ?? [];
  kinds = KINDS;

  get tabs() {
    return this.kinds.map((kind) => ({
      kind,
      label: i18n(`discourse_user_cosmetics.kinds.${kind}`),
      count: this.items.filter((item) => item.kind === kind).length,
      active: kind === this.activeKind,
    }));
  }

  get visibleItems() {
    return this.items.filter((item) => item.kind === this.activeKind);
  }

  decorateItem(item) {
    return {
      ...item,
      previewStyle: this.previewStyleFor(item),
      groupsLabel:
        item.group_names && item.group_names.length
          ? item.group_names.join(", ")
          : i18n("discourse_user_cosmetics.admin.everyone"),
    };
  }

  previewStyleFor(item) {
    if (item.image_url) {
      const url = item.image_url.replace(/["\\\n\r]/g, "");
      return trustHTML(`background-image: url("${url}");`);
    }
    if (item.gradient_from && item.gradient_to) {
      return trustHTML(
        `background-image: linear-gradient(135deg, ${item.gradient_from}, ${item.gradient_to});`
      );
    }
    const layerImage = (item.layers ?? []).find(
      (layer) => layer.image_url
    )?.image_url;
    if (layerImage) {
      const url = layerImage.replace(/["\\\n\r]/g, "");
      return trustHTML(`background-image: url("${url}");`);
    }
    return trustHTML("");
  }

  @action
  setKind(kind, event) {
    if (!this.kinds.includes(kind)) {
      return;
    }

    this.activeKind = kind;
    this.editingItem = null;
    event?.currentTarget?.scrollIntoView({
      behavior: "smooth",
      block: "nearest",
      inline: "nearest",
    });
  }

  @action
  startNew() {
    this.isNew = true;
    this.editingItem = {
      kind: this.activeKind,
      name: "",
      description: "",
      image_url: null,
      image_upload_id: null,
      raw_image_url: "",
      gradient_from: "",
      gradient_to: "",
      glow_color: "",
      rarity_label: "",
      rarity_color: "",
      sort_order: this.visibleItems.length,
      enabled: true,
      is_default: false,
      group_ids: [],
      effect_inner_width: 1200,
      effect_overflow_top: 300,
      effect_overflow_bottom: 140,
      effect_overflow_horizontal: 60,
      effect_side_offset_top: 0,
      effect_side_offset_bottom: 0,
      layers: [],
    };
  }

  @action
  startEdit(item) {
    this.isNew = false;
    this.editingItem = {
      ...item,
      group_ids: [...(item.group_ids ?? [])],
      layers: (item.layers ?? []).map((layer) => ({ ...layer })),
    };
  }

  @action
  cancelEdit() {
    this.editingItem = null;
  }

  @action
  afterSave(savedItem) {
    const decorated = this.decorateItem(savedItem);
    if (this.isNew) {
      this.items = [...this.items, decorated];
    } else {
      this.items = this.items.map((item) =>
        item.id === decorated.id ? decorated : item
      );
    }
    this.editingItem = null;
  }

  @action
  afterDelete(item) {
    this.items = this.items.filter((existing) => existing.id !== item.id);
    if (this.editingItem?.id === item.id) {
      this.editingItem = null;
    }
  }

  @action
  deleteItem(item) {
    return this.modal.show(UserCosmeticsDeleteItemModal, {
      model: {
        item,
        onDeleted: this.afterDelete,
      },
    });
  }

  <template>
    <div class="duc-admin-page">
      <div class="duc-admin-header">
        <div class="duc-admin-heading">
          <h2>{{i18n "discourse_user_cosmetics.admin.title"}}</h2>
          <p class="duc-admin-intro">{{i18n
              "discourse_user_cosmetics.admin.intro"
            }}</p>
        </div>

        <DButton
          class="btn-primary duc-admin-new-item"
          @action={{this.startNew}}
          @icon="plus"
          @translatedLabel={{i18n "discourse_user_cosmetics.admin.new_item"}}
        />
      </div>

      <section class="admin-controls duc-admin-controls">
        <nav aria-label={{i18n "discourse_user_cosmetics.admin.title"}}>
          <ul class="nav nav-pills duc-admin-kind-nav" role="tablist">
            {{#each this.tabs as |tab|}}
              <li role="presentation">
                <button
                  aria-selected={{if tab.active "true" "false"}}
                  class={{if tab.active "active"}}
                  role="tab"
                  type="button"
                  {{on "click" (fn this.setKind tab.kind)}}
                >
                  <span class="duc-admin-kind-label">{{tab.label}}</span>
                  <span
                    aria-hidden="true"
                    class="duc-admin-kind-count"
                  >{{tab.count}}</span>
                </button>
              </li>
            {{/each}}
          </ul>
        </nav>
      </section>

      {{#if this.editingItem}}
        <UserCosmeticsAdminForm
          @groups={{this.groups}}
          @isNew={{this.isNew}}
          @item={{this.editingItem}}
          @onCancel={{this.cancelEdit}}
          @onSaved={{this.afterSave}}
        />
      {{/if}}

      {{#if this.visibleItems.length}}
        <div class="duc-admin-table-wrap">
          <table class="duc-admin-table">
            <thead>
              <tr>
                <th>{{i18n
                    "discourse_user_cosmetics.admin.table.preview"
                  }}</th>
                <th>{{i18n "discourse_user_cosmetics.admin.table.name"}}</th>
                <th>{{i18n "discourse_user_cosmetics.admin.table.group"}}</th>
                <th>{{i18n "discourse_user_cosmetics.admin.table.owners"}}</th>
                <th>{{i18n "discourse_user_cosmetics.admin.table.enabled"}}</th>
                <th>{{i18n "discourse_user_cosmetics.admin.table.actions"}}</th>
              </tr>
            </thead>
            <tbody>
              {{#each this.visibleItems as |item|}}
                <tr>
                  <td
                    class="duc-admin-preview-cell"
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.preview"
                    }}
                  >
                    <div
                      class="duc-admin-preview-swatch"
                      style={{item.previewStyle}}
                    ></div>
                  </td>
                  <td
                    class="duc-admin-name-cell"
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.name"
                    }}
                  >
                    <div class="duc-admin-name-copy">
                      <div class="duc-admin-name-line">
                        <span class="duc-admin-item-name">{{item.name}}</span>
                        {{#if item.is_default}}
                          <span class="duc-admin-default-badge">{{i18n
                              "discourse_user_cosmetics.admin.default_badge"
                            }}</span>
                        {{/if}}
                      </div>
                      {{#if item.description}}
                        <span
                          class="duc-admin-item-description"
                        >{{item.description}}</span>
                      {{/if}}
                    </div>
                  </td>
                  <td
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.group"
                    }}
                  >
                    {{item.groupsLabel}}
                  </td>
                  <td
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.owners"
                    }}
                  >
                    {{item.owner_count}}
                  </td>
                  <td
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.enabled"
                    }}
                  >
                    <span
                      class={{if
                        item.enabled
                        "duc-admin-status-badge duc-admin-status-badge--enabled"
                        "duc-admin-status-badge duc-admin-status-badge--disabled"
                      }}
                    >
                      {{if
                        item.enabled
                        (i18n "discourse_user_cosmetics.admin.status.enabled")
                        (i18n "discourse_user_cosmetics.admin.status.disabled")
                      }}
                    </span>
                  </td>
                  <td
                    class="duc-admin-row-actions"
                    data-label={{i18n
                      "discourse_user_cosmetics.admin.table.actions"
                    }}
                  >
                    <div class="duc-admin-row-action-buttons">
                      <DButton
                        class="btn-small duc-admin-edit-item"
                        @action={{fn this.startEdit item}}
                        @icon="pencil"
                        @translatedLabel={{i18n
                          "discourse_user_cosmetics.admin.edit_item"
                        }}
                      />
                      <DButton
                        class="btn-small btn-danger duc-admin-delete-item"
                        @action={{fn this.deleteItem item}}
                        @icon="trash-can"
                        @translatedLabel={{i18n
                          "discourse_user_cosmetics.admin.delete"
                        }}
                      />
                    </div>
                  </td>
                </tr>
              {{/each}}
            </tbody>
          </table>
        </div>
      {{else}}
        <p class="duc-admin-empty">{{i18n
            "discourse_user_cosmetics.admin.no_items"
          }}</p>
      {{/if}}
    </div>
  </template>
}
