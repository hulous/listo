# One-click unsubscribe from reminder emails, without signing in.
# GET shows a confirmation button (link scanners and prefetchers must not
# unsubscribe anyone); POST performs it. Mail clients POST directly (RFC 8058).
class UnsubscribesController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  # Mail clients send the one-click POST without a CSRF token.
  skip_forgery_protection only: :create

  before_action :set_user

  def show; end

  def create
    @user.update!(reminders_enabled: false)
    redirect_to(root_path, notice: t(".done"))
  end

  private

  def set_user
    @user = User.find_by_token_for(:unsubscribe, params[:token])

    redirect_to(root_path, alert: t("unsubscribes.invalid")) unless @user
  end
end
