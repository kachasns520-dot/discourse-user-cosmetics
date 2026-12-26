# frozen_string_literal: true

class LocalizeDefaultCosmeticsZhCn < ActiveRecord::Migration[7.1]
  NAMES = {
    "Golden Ring" => { "zh_CN" => "黄金指环", "en" => "Golden Ring", "aliases" => ["Altın Halka"] },
    "Neon Purple" => { "zh_CN" => "霓虹紫", "en" => "Neon Purple", "aliases" => ["Neon Mor"] },
    "Fire Ring" => { "zh_CN" => "烈焰环", "en" => "Fire Ring", "aliases" => ["Alev Çemberi"] },
    "Ice Blue" => { "zh_CN" => "冰蓝", "en" => "Ice Blue", "aliases" => ["Buz Mavisi"] },
    "Forest Leaf" => { "zh_CN" => "森林之叶", "en" => "Forest Leaf", "aliases" => ["Orman Yaprağı"] },
    "Sunset" => { "zh_CN" => "日落", "en" => "Sunset", "aliases" => ["Gün Batımı"] },
    "Ocean" => { "zh_CN" => "海洋", "en" => "Ocean", "aliases" => ["Okyanus"] },
    "Emerald" => { "zh_CN" => "翡翠", "en" => "Emerald", "aliases" => ["Zümrüt"] },
    "Midnight" => { "zh_CN" => "午夜", "en" => "Midnight", "aliases" => ["Gece Yarısı"] },
    "Pink Dream" => { "zh_CN" => "粉色梦境", "en" => "Pink Dream", "aliases" => ["Pembe Düş"] },
    "Stardust" => { "zh_CN" => "星尘", "en" => "Stardust", "aliases" => ["Yıldız Tozu"] },
    "Forest" => { "zh_CN" => "森林", "en" => "Forest", "aliases" => ["Orman"] },
    "Volcanic" => { "zh_CN" => "火山", "en" => "Volcanic", "aliases" => ["Volkanik"] },
  }.freeze

  RARITIES = {
    "Legendary" => { "zh_CN" => "传说", "en" => "Legendary", "aliases" => ["Efsanevi"] },
    "Rare" => { "zh_CN" => "稀有", "en" => "Rare", "aliases" => ["Nadir"] },
    "Common" => { "zh_CN" => "普通", "en" => "Common", "aliases" => ["Sıradan"] },
  }.freeze

  def up
    return unless table_exists?(:discourse_user_cosmetics_items)

    locale = default_locale
    NAMES.each do |canonical, values|
      target = values[locale] || values["en"]
      candidates = [canonical, values["zh_CN"], *values["aliases"]].compact.uniq
      update_items(column: :name, from: candidates, to: target, locale: locale)
    end

    RARITIES.each do |canonical, values|
      target = values[locale] || values["en"]
      candidates = [canonical, values["zh_CN"], *values["aliases"]].compact.uniq
      update_items(column: :rarity_label, from: candidates, to: target, locale: locale)
    end
  end

  def down
    return unless table_exists?(:discourse_user_cosmetics_items)

    NAMES.each do |canonical, values|
      candidates = [values["zh_CN"], canonical, *values["aliases"]].compact.uniq
      update_items(column: :name, from: candidates, to: values["en"], locale: "en")
    end

    RARITIES.each do |canonical, values|
      candidates = [values["zh_CN"], canonical, *values["aliases"]].compact.uniq
      update_items(column: :rarity_label, from: candidates, to: values["en"], locale: "en")
    end
  end

  private

  def default_locale
    defined?(SiteSetting) && SiteSetting.default_locale.to_s.start_with?("zh") ? "zh_CN" : "en"
  end

  def update_items(column:, from:, to:, locale:)
    scope =
      if locale == "zh_CN" || column == :name
        "image_url LIKE '/plugins/discourse-user-cosmetics/default-cosmetics/%' " \
          "OR (kind = 'nameplate' AND image_url IS NULL AND gradient_from IS NOT NULL)"
      else
        "image_url LIKE '/plugins/discourse-user-cosmetics/default-cosmetics/%' " \
          "OR (kind = 'nameplate' AND image_url IS NULL AND gradient_from IS NOT NULL)"
      end

    execute <<~SQL
      UPDATE discourse_user_cosmetics_items
      SET #{column} = #{quote(to)}, updated_at = CURRENT_TIMESTAMP
      WHERE #{column} IN (#{from.map { |value| quote(value) }.join(", ")})
        AND (#{scope})
    SQL
  end

  def quote(value)
    connection.quote(value)
  end
end
