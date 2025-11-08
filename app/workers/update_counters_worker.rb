class UpdateCountersWorker
  include Sidekiq::Worker
  sidekiq_options queue: :counters, retry: 1

  def perform
    Application.find_each(batch_size: 500) do |app|
      count = Chat.where(application_id: app.id).count
      app.update_columns(chats_count: count)
    end

    Chat.find_each(batch_size: 500) do |chat|
      count = Message.where(chat_id: chat.id).count
      chat.update_columns(messages_count: count)
    end
  end
end