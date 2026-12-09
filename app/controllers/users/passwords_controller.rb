# Devise's password-reset controller. Limiting requests stops attackers from
# using it to flood someone's inbox (or our email bill).
class Users::PasswordsController < Devise::PasswordsController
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
