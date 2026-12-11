class AddPositionToActiveStorageAttachments < ActiveRecord::Migration[8.1]
  # Lets a tour's photos be put in order in the admin; photos uploaded later have no position and go last.
  def change
    add_column :active_storage_attachments, :position, :integer
  end
end
