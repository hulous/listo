require "rails_helper"

RSpec.describe "Health check", type: :request do
  describe "GET /up" do
    it "returns an ok status when the database is available" do
      allow(HealthCheck).to receive(:database_ok?).and_return(true)

      get rails_health_check_path

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq("status" => "ok")
    end

    it "returns service unavailable when the database is unavailable" do
      allow(HealthCheck).to receive(:database_ok?).and_return(false)

      get rails_health_check_path

      expect(response).to have_http_status(:service_unavailable)
      expect(response.parsed_body).to eq("status" => "unavailable", "database" => false)
    end

    it "does not require authentication" do
      allow(HealthCheck).to receive(:database_ok?).and_return(true)

      get rails_health_check_path

      expect(response).not_to redirect_to(new_user_session_path)
    end
  end
end
