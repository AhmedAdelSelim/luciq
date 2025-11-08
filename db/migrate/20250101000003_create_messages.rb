class CreateMessages < ActiveRecord::Migration[7.1]
  def change
    create_table :messages do |t|
      t.references :chat, null: false, foreign_key: true, index: true
      t.bigint :number, null: false
      t.text :body, null: false
      t.timestamps
    end

    add_index :messages, [:chat_id, :number], unique: true
    add_index :messages, [:chat_id, :created_at]
  end
end