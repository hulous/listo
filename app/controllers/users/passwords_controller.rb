# Devise's password-reset controller. Limiting requests stops attackers from
# using it to flood someone's inbox (or our email bill).
class Users::PasswordsController < Devise::PasswordsController
  skip_before_action :authenticate_user!
  skip_before_action :require_no_authentication

  rate_limit(
    to: 5,
    within: 15.minutes,
    only: :create,
    with: -> {
      redirect_to(
        new_user_password_path,
        alert: t("rate_limit.exceeded")
      )
    }
  )
end
