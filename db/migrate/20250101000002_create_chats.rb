class CreateChats < ActiveRecord::Migration[7.1]
  def change
    create_table :chats do |t|
      t.references :application, null: false, foreign_key: true, index: true
      t.bigint :number, null: false
      t.integer :messages_count, null: false, default: 0
      t.timestamps
    end

    add_index :chats, [:application_id, :number], unique: true
    add_index :chats, :messages_count
  end
end