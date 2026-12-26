# frozen_string_literal: true

module ::DiscourseUserCosmetics
  class Seeder
    BASE_URL = "/plugins/discourse-user-cosmetics/default-cosmetics"

    LOCALIZED_NAMES = {
      "Golden Ring" => { "zh_CN" => "黄金指环", "en" => "Golden Ring" },
      "Neon Purple" => { "zh_CN" => "霓虹紫", "en" => "Neon Purple" },
      "Fire Ring" => { "zh_CN" => "烈焰环", "en" => "Fire Ring" },
      "Ice Blue" => { "zh_CN" => "冰蓝", "en" => "Ice Blue" },
      "Forest Leaf" => { "zh_CN" => "森林之叶", "en" => "Forest Leaf" },
      "Sunset" => { "zh_CN" => "日落", "en" => "Sunset" },
      "Ocean" => { "zh_CN" => "海洋", "en" => "Ocean" },
      "Emerald" => { "zh_CN" => "翡翠", "en" => "Emerald" },
      "Midnight" => { "zh_CN" => "午夜", "en" => "Midnight" },
      "Pink Dream" => { "zh_CN" => "粉色梦境", "en" => "Pink Dream" },
      "Stardust" => { "zh_CN" => "星尘", "en" => "Stardust" },
      "Forest" => { "zh_CN" => "森林", "en" => "Forest" },
      "Volcanic" => { "zh_CN" => "火山", "en" => "Volcanic" },
    }.freeze

    LOCALIZED_RARITIES = {
      "Legendary" => { "zh_CN" => "传说", "en" => "Legendary" },
      "Rare" => { "zh_CN" => "稀有", "en" => "Rare" },
      "Common" => { "zh_CN" => "普通", "en" => "Common" },
    }.freeze

    def self.seed_defaults!
      return if DiscourseUserCosmetics::Item.exists?

      seed_frames!
      seed_nameplates!
      seed_card_decorations!
    rescue => e
      Rails.logger.warn("[discourse-user-cosmetics] default seed skipped (#{e.class}: #{e.message})")
    end

    def self.localized(value, table)
      locale = SiteSetting.default_locale.to_s.start_with?("zh") ? "zh_CN" : "en"
      table.dig(value, locale) || value
    end

    def self.seed_frames!
      [
        { name: "Golden Ring", file: "frame-gold.png", rarity_label: "Legendary", rarity_color: "#f4b942" },
        { name: "Neon Purple", file: "frame-neon-purple.png", rarity_label: "Rare", rarity_color: "#b24bf3" },
        { name: "Fire Ring", file: "frame-fire.png", rarity_label: "Rare", rarity_color: "#ff6b35" },
        { name: "Ice Blue", file: "frame-ice.png", rarity_label: "Common", rarity_color: "#4fd3e8" },
        { name: "Forest Leaf", file: "frame-leaf.png", rarity_label: "Common", rarity_color: "#4caf50" },
      ].each_with_index do |f, i|
        DiscourseUserCosmetics::Item.create!(
          kind: "avatar_frame",
          name: localized(f[:name], LOCALIZED_NAMES),
          image_url: "#{BASE_URL}/#{f[:file]}",
          rarity_label: localized(f[:rarity_label], LOCALIZED_RARITIES),
          rarity_color: f[:rarity_color],
          sort_order: i,
          is_default: i.zero?,
        )
      end
    end

    def self.seed_nameplates!
      [
        { name: "Sunset", gradient_from: "#ff512f", gradient_to: "#f09819" },
        { name: "Ocean", gradient_from: "#2193b0", gradient_to: "#6dd5ed" },
        { name: "Emerald", gradient_from: "#11998e", gradient_to: "#38ef7d" },
        { name: "Midnight", gradient_from: "#0f2027", gradient_to: "#2c5364" },
        { name: "Pink Dream", gradient_from: "#ee9ca7", gradient_to: "#ffdde1" },
      ].each_with_index do |n, i|
        DiscourseUserCosmetics::Item.create!(
          kind: "nameplate",
          name: localized(n[:name], LOCALIZED_NAMES),
          gradient_from: n[:gradient_from],
          gradient_to: n[:gradient_to],
          sort_order: i,
          is_default: i.zero?,
        )
      end
    end

    def self.seed_card_decorations!
      [
        { name: "Stardust", file: "card-stardust.png" },
        { name: "Forest", file: "card-forest.png" },
        { name: "Volcanic", file: "card-lava.png" },
      ].each_with_index do |d, i|
        DiscourseUserCosmetics::Item.create!(
          kind: "card_decoration",
          name: localized(d[:name], LOCALIZED_NAMES),
          image_url: "#{BASE_URL}/#{d[:file]}",
          sort_order: i,
          is_default: i.zero?,
        )
      end
    end
  end
end
