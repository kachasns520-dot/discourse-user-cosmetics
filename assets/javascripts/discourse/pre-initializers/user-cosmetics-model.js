import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "user-cosmetics-model",
  before: "inject-discourse-objects",
  initialize() {
    withPluginApi((api) => {
      // The cosmetics payload must be attached to the user model very early.
      if (typeof api.addModelField === "function") {
        api.addModelField("user", "cosmetics", { defaultValue: null });
      }
    });
  },
};