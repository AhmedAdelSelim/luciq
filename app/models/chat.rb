class Chat < ApplicationRecord
  belongs_to :application
  has_many :messages, dependent: :destroy

  validates :number, presence: true
  validates :number, uniqueness: { scope: :application_id }
end