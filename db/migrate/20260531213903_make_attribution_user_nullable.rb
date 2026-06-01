class MakeAttributionUserNullable < ActiveRecord::Migration[8.1]
  def change
    # Creator/uploader is for attribution only; a shared project or version
    # should survive if that user's account is ever removed.
    change_column_null :projects, :user_id, true
    change_column_null :versions, :user_id, true
  end
end
