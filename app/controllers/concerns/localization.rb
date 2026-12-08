# Picks the language for each request, in this order:
#   1. ?locale=fr in the URL (the language links in the footer) — remembered
#   2. the signed-in user's saved preference
#   3. the cookie set by an earlier ?locale= visit
#   4. the browser's Accept-Language header
#   5. the default locale (English)
module Localization
  extend ActiveSupport::Concern

  included do
    around_action :switch_locale
  end

  private

  def switch_locale(&action)
    locale = \
      locale_from_params || \
      locale_from_user   || \
      locale_from_cookie || \
      locale_from_header || \
      I18n.default_locale

    I18n.with_locale(locale, &action)
  end

  def locale_from_params
    locale = supported(params[:locale])
    return unless locale

    cookies.permanent[:locale] = { value: locale, same_site: :lax }
    current_user.update_column(:locale, locale) if user_signed_in? && current_user.locale != locale

    locale
  end

  def locale_from_user
    supported(current_user.locale) if user_signed_in?
  end

  def locale_from_cookie
    supported(cookies[:locale])
  end

  # "fr-CH,fr;q=0.9,en;q=0.8" -> :fr (first supported language, by preference order)
  def locale_from_header
    request.get_header("HTTP_ACCEPT_LANGUAGE").to_s
      .split(",")
      .map { |part| part.split(";").first.to_s.strip.split("-").first }
      .filter_map { |code| supported(code) }
      .first
  end

  def supported(code)
    code = code.to_s.downcase
    code.to_sym if I18n.available_locales.map(&:to_s).include?(code)
  end
end
