# Devise's sign-up controller, limited to slow down mass account creation.
class Users::RegistrationsController < ::Devise::RegistrationsController
  skip_before_action :authenticate_user!

  rate_limit(
    to: 5,
    within: 15.minutes,
    only: :create,
    with: -> {
      redirect_to(
        new_user_registration_path,
        alert: t("rate_limit.exceeded")
      )
    }
  )
end
