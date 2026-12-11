class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "Listo <no-reply@listo.local>")

  layout "mailer"
end
