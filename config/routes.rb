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
  # Trip planning. Its one address is /plan-your-trip/ with the slash (plan_path writes it; the page 301s there).
  get "plan-your-trip" => "pages#plan", as: :plan, trailing_slash: true
  post "plan-your-trip/request" => "trip_requests#create", as: :trip_requests
  get "plan-your-trip/thank-you" => "trip_requests#thanks", as: :plan_thanks
  get "sitemap.xml" => "sitemaps#show", as: :sitemap, defaults: { format: :xml }
  resource :contact, only: %i[show create]

  # Newsletter stories since moved to the blog: their old address 301s to the new one, so links in sent emails and
  # search rankings carry over. Before the newsletter routes, so these win. Old slug => blog slug.
  {
    "venetian-lagoon-wineries" => "venetian-lagoon-wineries",
    "music-of-st-peters-basilica" => "music-of-st-peters-basilica",
    "eremito-vacation-for-the-soul-umbria" => "eremito-vacation-for-the-soul-umbria",
    "baia-roman-resort-you-visit-in-a-wetsuit" => "baia-roman-resort-you-visit-in-a-wetsuit",
    "gardens-fit-for-popes-and-cardinals" => "papal-gardens-day-trips-from-rome",
    "best-masserie-in-puglia" => "best-masserie-in-puglia",
    "tenuta-vannulo-best-buffalo-mozzarella" => "tenuta-vannulo-best-buffalo-mozzarella"
  }.each do |old_slug, slug|
    get "newsletter/#{old_slug}", to: redirect("/blog/#{slug}", status: 301)
  end
  # Eye for Italy, the monthly newsletter: its current issue, whose stories are blog posts. The other old newsletter
  # stories were retired, so their addresses lead to the newsletter page.
  get "newsletter" => "newsletters#show", as: :newsletter
  get "newsletter/*story", to: redirect("/newsletter", status: 301), format: false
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
