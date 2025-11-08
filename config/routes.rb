Rails.application.routes.draw do
  resources :applications, param: :token do
    resources :chats, param: :number, only: [:index, :create, :show]
    resources :messages, only: [:index, :create]
    get '/chats/:number/messages/search', to: 'messages#search'
  end
end
