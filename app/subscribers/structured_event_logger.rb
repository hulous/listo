# Receives every event published with Rails.event.notify (Rails 8.1's
# structured event reporter) and writes it to the log as structured data.
class StructuredEventLogger
  def initialize(logger = Rails.logger)
    @logger = logger
  end

  def emit(event)
    set_event(event)

    @logger.info(
      event: @event[:name],
      payload: payload,
      context: @event[:context],
      tags: @event[:tags]
    )
  end

  private

  def payload
    @payload ||= @event[:payload].respond_to?(:to_h) ? @event[:payload].to_h : { value: @event[:payload].to_s }
  end

  def set_event(event)
    @event ||= event
  end
end
