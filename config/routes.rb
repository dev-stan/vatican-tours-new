Rails.application.routes.draw do
  mount_avo
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"

  get "about" => "pages#about", as: :about
  get "privacy" => "pages#privacy", as: :privacy
  # Tailor-made private trips; linked from the home page banner, not the header (yet).
  get "plan-your-trip" => "pages#plan", as: :plan
  resource :contact, only: %i[show create]

  # The travel newsletter: /newsletter and /newsletter/<slug>.
  resources :newsletter_articles, path: "newsletter", only: %i[index show], param: :slug
  # The current email newsletter edition, as sent through Elastic Email, for previewing in a browser.
  get "newsletter-preview" => "newsletter_previews#show", as: :newsletter_preview
  # Travel tips guides (header) and the blog (footer), whose posts each support a guide.
  resources :travel_tips, path: "travel-tips", only: %i[index show], param: :slug
  resources :blog_posts, path: "blog", only: %i[index show], param: :slug

  resources :tours, only: :show, param: :slug do
    get "booked/:token", action: :booked, on: :member, as: :booked
  end

  resources :bookings, only: :create

  # Region pages, /vatican-tours, /day-trips-from-rome and the like: any slug with a file in config/region_pages.
  # Last, so they never shadow another route.
  region_page = ->(request) { RegionPage.slugs.include?(request.path_parameters[:slug]) }
  get ":slug" => "regions#show", as: :region, constraints: region_page
  # The earlier design, tours in titled groups, kept for comparison.
  get ":slug/old" => "regions#show", as: :grouped_region, constraints: region_page, defaults: { grouped: true }
end
