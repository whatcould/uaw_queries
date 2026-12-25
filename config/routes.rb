Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  resources :db_sources, only: [ :index, :show ], path: "sources" do
    get '/version/:version_id' => 'db_sources#version', on: :member, as: :version
  end
  get '/source_lookup/:database_id/:source_name' => 'db_sources#lookup'
  resources :db_tables, only: [ :index, :show ], path: "tables"
  get '/tables/compare/:table_name' => 'db_tables#compare', as: :table_compare
  resources :streams, only: [ :index, :show ]
  resources :databases, only: [ :index ] do
    resources :streams, only: [ :index ]
    resources :db_sources, only: [ :index ], path: "sources"
    resources :db_tables, only: [ :index ], path: "tables"
  end

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "streams#index"
end
