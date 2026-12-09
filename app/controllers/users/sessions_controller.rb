# Devise's sign-in controller, with brute-force protection.
class Users::SessionsController < Devise::SessionsController
  rate_limit(
    to: 5,
    within: 15.minutes,
    only: :create,
    with: -> {
      redirect_to(
        new_user_session_path,
        alert: t("rate_limit.exceeded")
      )
    }
  )
end
