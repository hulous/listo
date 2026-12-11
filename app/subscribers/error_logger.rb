# Receives every error reported through Rails.error: unhandled exceptions in
# requests and jobs, plus anything reported with Rails.error.report.
#
# This one writes the error to the log as structured data. To send errors to
# a tracking service instead, add its gem (sentry-rails, honeybadger, appsignal…):
# they subscribe to Rails.error themselves, and this class can stay as a fallback.
class ErrorLogger
  def initialize(logger = Rails.logger)
    @logger = logger
  end

  def report(error, handled:, severity:, context:, source: nil)
    @logger.error(
      event: "error",
      error_class: error.class.name,
      error_message: error.message,
      backtrace: Array(error.backtrace).first(10),
      handled: handled,
      severity: severity,
      source: source,
      context: context.except(:controller, :job).transform_values(&:to_s)
    )
  end
end
