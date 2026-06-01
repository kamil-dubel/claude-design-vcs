class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      # Creator, for attribution. Nullable so a shared project survives if its
      # creator's account is ever removed.
      t.references :user, foreign_key: true

      t.timestamps
    end
  end
end
