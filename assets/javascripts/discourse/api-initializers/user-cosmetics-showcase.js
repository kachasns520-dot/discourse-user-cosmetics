import { apiInitializer } from "discourse/lib/api";
import UserCosmeticsShowcase from "../components/user-cosmetics-showcase.gjs";

export default apiInitializer((api) => {
  if (typeof api.renderInOutlet !== "function") {
    return;
  }

  api.renderInOutlet("user-profile-primary", UserCosmeticsShowcase);
});
