class CreateVersions < ActiveRecord::Migration[8.1]
  def change
    create_table :versions do |t|
      t.integer :number, null: false
      t.string :entry_path
      t.references :project, null: false, foreign_key: true
      # Uploader, for attribution. Nullable (see CreateProjects).
      t.references :user, foreign_key: true

      t.timestamps
    end

    add_index :versions, [ :project_id, :number ], unique: true
  end
end
