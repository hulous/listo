# Settings page where users create and revoke their API tokens.
class ApiTokensController < ApplicationController
  skip_after_action :verify_authorized, only: :index

  def index
    @api_tokens = policy_scope(ApiToken).order(created_at: :desc)
    @api_token = ApiToken.new
  end

  def create
    @api_token = authorize current_user.api_tokens.build(params.expect(api_token: [ :name ]))

    if @api_token.save
      # Shown exactly once: we cannot display it again, we only keep its digest.
      flash[:api_token] = @api_token.raw_token
      redirect_to(api_tokens_path, notice: t(".created"))

      return
    end

    @api_tokens = policy_scope(ApiToken).order(created_at: :desc)
    render(:index, status: :unprocessable_content)
  end

  def destroy
    api_token = authorize policy_scope(ApiToken).find(params[:id])
    api_token.destroy!

    redirect_to(api_tokens_path, notice: t(".revoked"), status: :see_other)
  end
end
