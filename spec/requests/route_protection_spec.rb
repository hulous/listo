require "rails_helper"

# Walks every route of the application and checks that an anonymous visitor
# is turned away. A new controller that forgets authentication fails here,
# even if nobody remembered to write a spec for it.
RSpec.describe "Route protection", type: :request do
  # Routes that are public on purpose. Keep this list short and reviewed.
  PUBLIC_ROUTES = {
    "pages#home" => "public landing page",
    "rails/health#show" => "health check for load balancers",
    "unsubscribes#show" => "token-authenticated unsubscribe link",
    "unsubscribes#create" => "token-authenticated one-click unsubscribe"
  }.freeze

  app_routes = Rails.application.routes.routes.filter_map do |route|
    controller, action = route.defaults.values_at(:controller, :action)
    next if controller.nil? || action.nil?
    next if controller.start_with?("devise/", "users/", "rails/", "action_mailbox/", "turbo/")
    next if route.verb.blank?

    # "/" is the public home page for visitors (lists#index only for signed-in users).
    next if route.path.spec.to_s == "/"

    {
      endpoint: "#{controller}##{action}",
      verb: route.verb.split("|").first.downcase.to_sym,
      # Fill every :param in the path with an id that would exist.
      path: route.path.spec.to_s.sub("(.:format)", "").gsub(/:\w+/, "1"),
      api: controller.start_with?("api/")
    }
  end.uniq { |r| [ r[:verb], r[:path] ] }

  it "finds the application's routes" do
    expect(app_routes.size).to be > 20
  end

  app_routes.each do |route|
    next if PUBLIC_ROUTES.key?(route[:endpoint])

    it "protects #{route[:verb].upcase} #{route[:path]} (#{route[:endpoint]})" do
      process route[:verb], route[:path]

      if route[:api]
        expect(response).to have_http_status(:unauthorized)
      else
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
