class ChatsController < ApplicationController
  before_action :set_application

  def index
    chats = @application.chats.order(:number).limit(100)
    render json: chats.map { |c| { number: c.number, messages_count: c.messages_count, created_at: c.created_at } }
  end

  def show
    chat = @application.chats.find_by(number: params[:number].to_i)
    return render json: { error: 'Chat not found' }, status: :not_found unless chat
    render json: { number: chat.number, messages_count: chat.messages_count, created_at: chat.created_at }
  end

  def create
    seq_key = redis_chat_seq_key(@application.token)
    number = RedisClient.incr(seq_key)
    PersistChatWorker.perform_async(@application.token, number)
    render json: { number: number }, status: :accepted
  end

  private

  def set_application
    token = params[:application_token] || params[:token]
    id = RedisClient.get("app:id:#{token}")
    @application = id.present? ? Application.find_by(id: id) : Application.find_by(token: token)
    RedisClient.set("app:id:#{token}", @application.id) if @application
    render json: { error: 'Application not found' }, status: :not_found unless @application
  end

  def redis_chat_seq_key(token) = "app:#{token}:chat_seq"
end