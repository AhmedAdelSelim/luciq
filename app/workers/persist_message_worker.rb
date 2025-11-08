class PersistMessageWorker
  include Sidekiq::Worker
  sidekiq_options queue: :default, retry: 10

  def perform(application_token, chat_number, message_number, body)
    app = Application.find_by(token: application_token)
    return unless app

    chat = Chat.find_by(application_id: app.id, number: chat_number)
    unless chat
      # Retry later if chat not yet persisted
      self.class.perform_in(5, application_token, chat_number, message_number, body)
      return
    end

    msg = Message.find_or_create_by(chat_id: chat.id, number: message_number) { |m| m.body = body }

    ElasticsearchClient.index(
      index: 'messages',
      id: "msg:#{application_token}:#{chat_number}:#{message_number}",
      body: {
        application_token: application_token,
        chat_number: chat_number,
        message_number: message_number,
        body: msg.body,
        created_at: msg.created_at
      }
    )
  rescue => e
    Rails.logger.error "PersistMessageWorker failed: #{e.message}"
    raise
  end
end