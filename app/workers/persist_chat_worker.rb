class PersistChatWorker
  include Sidekiq::Worker
  sidekiq_options queue: :critical, retry: 10

  def perform(application_token, chat_number)
    app = Application.find_by(token: application_token)
    return unless app

    Chat.find_or_create_by(application_id: app.id, number: chat_number)
  rescue => e
    Rails.logger.error "PersistChatWorker failed: #{e.message}"
    raise
  end
end