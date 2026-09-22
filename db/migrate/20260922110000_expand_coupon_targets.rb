class ExpandCouponTargets < ActiveRecord::Migration[8.1]
  def change
    rename_table :coupon_products, :coupon_targets
    change_column_null :coupon_targets, :product_id, true
    add_reference :coupon_targets, :product_variant, foreign_key: true
    add_reference :coupon_targets, :collection, foreign_key: true
    add_column :coupon_targets, :tag, :string
    add_check_constraint :coupon_targets,
      "(CASE WHEN product_id IS NOT NULL THEN 1 ELSE 0 END + CASE WHEN product_variant_id IS NOT NULL THEN 1 ELSE 0 END + CASE WHEN collection_id IS NOT NULL THEN 1 ELSE 0 END + CASE WHEN tag IS NOT NULL THEN 1 ELSE 0 END) = 1",
      name: "coupon_target_single_scope"
    add_index :coupon_targets, [:coupon_id, :product_variant_id], unique: true,
      where: "product_variant_id IS NOT NULL", name: "index_coupon_targets_on_variant"
    add_index :coupon_targets, [:coupon_id, :collection_id], unique: true,
      where: "collection_id IS NOT NULL", name: "index_coupon_targets_on_collection"
    add_index :coupon_targets, [:coupon_id, :tag], unique: true,
      where: "tag IS NOT NULL", name: "index_coupon_targets_on_tag"
  end
end
