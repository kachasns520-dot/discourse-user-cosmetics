import Component from "@glimmer/component";
import { set } from "@ember/object";
import { next } from "@ember/runloop";
import { service } from "@ember/service";
import {
  COSMETICS_CHANGE_EVENT,
  cosmeticsUsername,
  fetchLatestCosmetics,
  matchesCosmeticsChange,
} from "../lib/duc-live-cosmetics.js";

export default class UserCosmeticsLiveSync extends Component {
  @service appEvents;
  @service currentUser;

  constructor() {
    super(...arguments);
    this.appEvents.on(
      COSMETICS_CHANGE_EVENT,
      this,
      this.refreshVisibleUserCosmetics
    );
    // PATCHED (loop): 不能在构造里改 user.cosmetics。
    // 构造函数运行在渲染过程中，此时卡片正在读 user.cosmetics（装扮装饰组件），
    // 同一次渲染里「先读后写」会让 Ember 抛
    // "You attempted to update ... which it had already been used previously
    //  in the same computation"，整个卡片渲染中断：
    // 卡片画出来了，但 didInsertElement 没跑完 → 点击外部关闭的监听器没挂上，
    // 表现就是「资料卡打开后关不掉」。
    next(() => this.reconcileVisibleCurrentUser());
  }

  willDestroy() {
    this.appEvents.off(
      COSMETICS_CHANGE_EVENT,
      this,
      this.refreshVisibleUserCosmetics
    );
    super.willDestroy(...arguments);
  }

  get user() {
    return (
      this.args.outletArgs?.user ??
      this.args.outletArgs?.model ??
      this.args.model
    );
  }

  reconcileVisibleCurrentUser() {
    const user = this.user;
    if (
      !user ||
      this.currentUser?.cosmetics === undefined ||
      !matchesCosmeticsChange(user, { user_id: this.currentUser?.id })
    ) {
      return;
    }

    set(user, "cosmetics", this.currentUser.cosmetics);
  }

  async refreshVisibleUserCosmetics(data) {
    const user = this.user;
    if (!matchesCosmeticsChange(user, data)) {
      return;
    }

    if (data?.cosmetics !== undefined) {
      set(user, "cosmetics", data.cosmetics);
      return;
    }

    const cosmetics = await fetchLatestCosmetics(cosmeticsUsername(user));
    if (cosmetics === undefined || this.user !== user) {
      return;
    }

    set(user, "cosmetics", cosmetics);
  }

  <template></template>
}
