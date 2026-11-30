require "rails_helper"

RSpec.describe "Pages", type: :request do
  describe "GET /" do
    it "renders the home page" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:home)
      expect(response.body).to include("Listo")
      expect(response.body).to include("Your todo lists, shared and in sync.")
    end
  end

  describe "Get /up" do
    it "reports the application as healthy" do
      get rails_health_check_path

      expect(response).to have_http_status(:ok)
    end
  end
end
