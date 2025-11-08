class ApplicationsController < ApplicationController
  before_action :set_application, only: [:show, :update]

  def index
    apps = Application.order(created_at: :desc).limit(100)
    render json: apps.map { |a| serialize_application(a) }
  end

  def create
    app = Application.new(application_params)
    if app.save
      cache_application_id(app.token, app.id)
      render json: serialize_application(app), status: :created
    else
      render json: { errors: app.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
    render json: serialize_application(@application)
  end

  def update
    if @application.update(application_params)
      render json: serialize_application(@application)
    else
      render json: { errors: @application.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def application_params
    params.require(:application).permit(:name)
  end

  def set_application
    token = params[:token]
    id = RedisClient.get(redis_app_key(token))
    @application = id.present? ? Application.find_by(id: id) : Application.find_by(token: token)
    cache_application_id(token, @application&.id) if @application
    render json: { error: 'Application not found' }, status: :not_found unless @application
  end

  def serialize_application(app)
    { token: app.token, name: app.name, chats_count: app.chats_count, created_at: app.created_at }
  end

  def cache_application_id(token, id)
    RedisClient.set(redis_app_key(token), id) if token && id
  end

  def redis_app_key(token) = "app:id:#{token}"
end