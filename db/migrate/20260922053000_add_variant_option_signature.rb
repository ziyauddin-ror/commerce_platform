class AddVariantOptionSignature < ActiveRecord::Migration[8.1]
  def up
    add_column :product_variants, :option_signature, :string
    execute <<~SQL
      UPDATE product_variants AS variants
      SET option_signature = combinations.signature
      FROM (
        SELECT product_variant_id, string_agg(product_option_value_id::text, '-' ORDER BY product_option_value_id) AS signature
        FROM product_variant_values
        GROUP BY product_variant_id
      ) AS combinations
      WHERE variants.id = combinations.product_variant_id
    SQL
    add_index :product_variants, [:product_id, :option_signature], unique: true,
              where: "option_signature IS NOT NULL", name: "index_variants_on_product_and_option_signature"
  end

  def down
    remove_index :product_variants, name: "index_variants_on_product_and_option_signature"
    remove_column :product_variants, :option_signature
  end
end
