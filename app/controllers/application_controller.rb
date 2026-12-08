class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include Localization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # authenticate everywhere
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  after_action :verify_authorized, unless: :skip_authorization_check?
  after_action :verify_policy_scoped, if: -> { action_name == "index" && !skip_authorization_check? }

  rescue_from Pundit::NotAuthorizedError, with: :render_not_found

  private

  def skip_authorization_check?
    devise_controller?
  end

  def render_not_found
    respond_to do |format|
      format.html { render(file: Rails.public_path.join("404.html"), status: :not_found, layout: false) }

      format.any { head(:not_found) }
    end
  end

  # Let users change their reminder preference on the Devise account page.
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:account_update, keys: [ :reminders_enabled, :locale ])
  end
end
