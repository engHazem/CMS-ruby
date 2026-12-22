class CreateContents < ActiveRecord::Migration[8.1]
  def change
    create_table :contents do |t|
      t.string :name, null: false
      t.string :name_ar
      t.string :description
      t.string :description_ar
      t.string :image_path
      t.references :language, null: true, foreign_key: { on_delete: :nullify }
      t.references :translated, null: true, foreign_key: { to_table: :contents, on_delete: :nullify }

      t.timestamps
    end
  end
end
