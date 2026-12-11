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
  before_action :set_observability_context

  after_action :verify_authorized, unless: :skip_authorization_check?
  after_action :verify_policy_scoped, if: -> { action_name == "index" && !skip_authorization_check? }

  rescue_from Pundit::NotAuthorizedError, with: :render_not_found

  private

  # Attach the user to every structured event and error report of this request.
  def set_observability_context
    context = { user_id: current_user&.id, request_id: request.request_id }
    Rails.event.set_context(context)
    Rails.error.set_context(**context)
  end

  def skip_authorization_check?
    devise_controller?
  end

  def render_not_found
    I18n.with_locale(current_user&.locale || I18n.default_locale) do
      respond_to do |format|
        format.html { render "errors/not_found", status: :not_found }

        format.any { head(:not_found) }
      end
    end
  end

  # Let users change their reminder preference on the Devise account page.
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:account_update, keys: [ :reminders_enabled, :locale ])
  end
end
