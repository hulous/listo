# Devise's sign-in controller, with brute-force protection.
class Users::SessionsController < Devise::SessionsController
  skip_before_action :authenticate_user!

  rate_limit(
    to: 9,
    within: 3.minutes,
    only: :create,
    with: -> {
      redirect_to(
        new_user_session_path,
        alert: t("rate_limit.exceeded")
      )
    }
  )
end
