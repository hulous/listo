# Wire the structured event reporter and the error reporter to the log.
# In production the logger writes JSON (see config/environments/production.rb).
Rails.application.config.after_initialize do
  Rails.event.subscribe(StructuredEventLogger.new)
  Rails.error.subscribe(ErrorLogger.new)
end
