import { apiInitializer } from "discourse/lib/api";
import { i18n } from "discourse-i18n";

function translatedSettingName(setting) {
  if (!setting) {
    return null;
  }

  const key = `js.site_settings.humanized_names.${setting}`;
  const translated = i18n(key);

  if (!translated || translated === key || translated.startsWith("[")) {
    return null;
  }

  return translated;
}

export default apiInitializer((api) => {
  api.modifyClass("component:site-setting", {
    pluginId: "discourse-user-cosmetics-setting-labels",
    get settingName() {
      const setting = this.args?.setting || this.setting;
      return (
        translatedSettingName(setting?.setting) ||
        setting?.label ||
        setting?.humanized_name ||
        setting?.setting
      );
    },
  });
});
