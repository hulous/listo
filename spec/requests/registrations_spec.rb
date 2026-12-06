require "rails_helper"

RSpec.describe "Devise registrations", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user, reminders_enabled: true) }

  before do
    sign_in user
  end

  describe "GET /users/edit" do
    it "renders the translated account form" do
      get edit_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(I18n.t("devise.registrations.edit.title"))
      expect(response.body).to include(I18n.t("devise.registrations.edit.reminders_enabled"))
      expect(response.body).to include('name="user[reminders_enabled]"')
    end
  end

  describe "PUT /users" do
    it "updates the reminder preference" do
      put user_registration_path, params: {
        user: {
          reminders_enabled: false,
          current_password: "password"
        }
      }

      expect(response).to redirect_to(root_path)
      expect(user.reload.reminders_enabled).to be(false)
    end
  end
end
