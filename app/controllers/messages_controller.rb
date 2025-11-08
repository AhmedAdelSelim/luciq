class MessagesController < ApplicationController
  before_action :set_application_and_chat

  def index
    msgs = @chat.messages.order(:number).limit(100)
    render json: msgs.map { |m| { number: m.number, body: m.body, created_at: m.created_at } }
  end

  def create
    seq_key = redis_msg_seq_key(@application.token, @chat.number)
    number = RedisClient.incr(seq_key)
    PersistMessageWorker.perform_async(@application.token, @chat.number, number, message_params[:body])
    render json: { number: number }, status: :accepted
  end

  def search
    query = params[:q].to_s.strip
    return render json: { error: 'Missing query' }, status: :unprocessable_entity if query.empty?

    result = ElasticsearchClient.search(
      index: 'messages',
      body: {
        query: {
          bool: {
            must: [
              { term: { application_token: @application.token } },
              { term: { chat_number: @chat.number } },
              { match: { body: { query: query } } }
            ]
          }
        },
        sort: [{ message_number: { order: 'asc' } }],
        size: 100
      }
    )

    hits = result['hits']['hits'].map do |h|
      src = h['_source']
      { number: src['message_number'], body: src['body'], created_at: src['created_at'] }
    end
    render json: hits
  end

  private

  def message_params
    params.require(:message).permit(:body)
  end

  def set_application_and_chat
    token = params[:application_token] || params[:token]
    app_id = RedisClient.get("app:id:#{token}")
    @application = app_id.present? ? Application.find_by(id: app_id) : Application.find_by(token: token)
    RedisClient.set("app:id:#{token}", @application.id) if @application

    render json: { error: 'Application not found' }, status: :not_found and return unless @application

    @chat = @application.chats.find_by(number: params[:number].to_i)
    render json: { error: 'Chat not found (may still be persisting)' }, status: :not_found unless @chat
  end

  def redis_msg_seq_key(token, chat_number) = "chat:#{token}:#{chat_number}:msg_seq"
end