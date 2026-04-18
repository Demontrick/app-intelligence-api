Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post "/jobs", to: "jobs#create"
      get "/jobs/:id/status", to: "jobs#status"
      get "/results/:app_id", to: "results#show"
    end
  end

  get "/health", to: proc { [200, {}, ["OK"]] }
end