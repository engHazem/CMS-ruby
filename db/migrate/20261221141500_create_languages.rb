class CreateLanguages < ActiveRecord::Migration[8.1]
  def change
    create_table :languages do |t|
      t.string :name, null: false
      t.string :name_ar

      t.timestamps
    end
  end
end
