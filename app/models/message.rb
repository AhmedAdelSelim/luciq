class Message < ApplicationRecord
  belongs_to :chat

  validates :number, presence: true
  validates :number, uniqueness: { scope: :chat_id }
  validates :body, presence: true
end