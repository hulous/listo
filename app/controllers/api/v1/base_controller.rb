# Base class for the JSON API. ActionController::API is a slimmer stack
# without cookies, sessions, CSRF protection or view layouts.
class Api::V1::BaseController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods
  include Pundit::Authorization

  before_action :authenticate_api_token!

  # 300 requests per 5 minutes per token holder; then 429 Too Many Requests.
  rate_limit to: 300, within: 5.minutes, by: -> { current_user.id }, with: -> { render_error(:too_many_requests, "rate_limited") }

  # current_user is used by the jbuilder views (e.g. the caller's role on a list).
  helper_method :current_user

  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index

  rescue_from ActiveRecord::RecordNotFound, Pundit::NotAuthorizedError do
    render_error(:not_found, "not_found")
  end

  rescue_from ActionController::ParameterMissing do |error|
    render_error(:bad_request, "bad_request", detail: error.message)
  end

  rescue_from ActiveRecord::RecordInvalid do |error|
    render json: { error: "invalid", details: error.record.errors.as_json }, status: :unprocessable_content
  end

  private

  attr_reader :current_user

  # Pundit calls this to know who is asking.
  def pundit_user
    current_user
  end

  # Expects "Authorization: Bearer listo_…".
  def authenticate_api_token!
    api_token = authenticate_with_http_token { |token, _options| ApiToken.authenticate(token) }

    if api_token
      @current_user = api_token.user
    else
      headers["WWW-Authenticate"] = 'Bearer realm="Listo API"'
      render json: { error: "unauthorized" }, status: :unauthorized
    end
  end

  def render_error(status, code, detail: nil)
    render json: { error: code, detail: detail }.compact, status: status
  end

  def paginate(scope)
    @pagination = PaginatorService.new(scope, page: params[:page], per_page: 50)
    @pagination.records
  end
end
