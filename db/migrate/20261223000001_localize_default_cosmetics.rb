# frozen_string_literal: true

class LocalizeDefaultCosmetics < ActiveRecord::Migration[7.1]
  RENAMES = {
    "Altın Halka" => "Golden Ring",
    "Neon Mor" => "Neon Purple",
    "Alev Çemberi" => "Fire Ring",
    "Buz Mavisi" => "Ice Blue",
    "Orman Yaprağı" => "Forest Leaf",
    "Gün Batımı" => "Sunset",
    "Okyanus" => "Ocean",
    "Zümrüt" => "Emerald",
    "Gece Yarısı" => "Midnight",
    "Pembe Düş" => "Pink Dream",
    "Yıldız Tozu" => "Stardust",
    "Orman" => "Forest",
    "Volkanik" => "Volcanic",
  }.freeze
  RARITIES = {
    "Efsanevi" => "Legendary",
    "Nadir" => "Rare",
    "Sıradan" => "Common",
  }.freeze

  def up
    RENAMES.each do |old_name, new_name|
      execute <<~SQL
        UPDATE discourse_user_cosmetics_items
        SET name = #{connection.quote(new_name)}, updated_at = CURRENT_TIMESTAMP
        WHERE name = #{connection.quote(old_name)}
          AND (
            image_url LIKE '/plugins/discourse-user-cosmetics/default-cosmetics/%'
            OR (kind = 'nameplate' AND image_url IS NULL AND gradient_from IS NOT NULL)
          )
      SQL
    end

    RARITIES.each do |old_label, new_label|
      execute <<~SQL
        UPDATE discourse_user_cosmetics_items
        SET rarity_label = #{connection.quote(new_label)}, updated_at = CURRENT_TIMESTAMP
        WHERE rarity_label = #{connection.quote(old_label)}
          AND kind IN ('avatar_frame', 'nameplate', 'card_decoration')
      SQL
    end
  end

  def down
  end
end
