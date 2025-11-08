class Application < ApplicationRecord
  has_many :chats, dependent: :destroy

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true

  before_validation :ensure_token, on: :create

  private

  def ensure_token
    self.token ||= loop do
      t = SecureRandom.hex(16)
      break t unless Application.exists?(token: t)
    end
  end
end