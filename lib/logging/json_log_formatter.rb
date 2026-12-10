require "json"
require "logger"
require "active_support/tagged_logging"

# Formats every log line as one JSON object, so log platforms (Loki,
# Datadog, CloudWatch, `jq` on the server) can filter on fields instead
# of parsing text. Tags pushed by `config.log_tags` (the request id)
# become fields. A Hash passed to the logger is merged into the line.
#
#   {"time":"2026-11-29T10:15:02.123Z","level":"INFO","request_id":"6f1c…","message":"Completed 200 OK in 12ms"}
module Logging
  class JsonLogFormatter < ::Logger::Formatter
    include ActiveSupport::TaggedLogging::Formatter

    def call(severity, time, _progname, message)
      line = { time: time.utc.iso8601(3), level: severity }
      line[:request_id] = current_tags.first if current_tags.any?
      line.merge!(message.is_a?(Hash) ? message : { message: msg2str(message).strip })

      "#{JSON.generate(line)}\n"
    end
  end
end
