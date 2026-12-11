require "rails_helper"

RSpec.describe StructuredEventLogger do
  subject(:subscriber) { described_class.new(logger) }

  let(:logger) { instance_double(Logger, info: nil) }

  it "writes the event name, payload, context, and tags" do
    event = {
      name: "tasks.created",
      payload: { task_id: 42 },
      context: { user_id: 7 },
      tags: [ "tasks" ]
    }

    subscriber.emit(event)

    expect(logger).to have_received(:info).with(
      event: "tasks.created",
      payload: { task_id: 42 },
      context: { user_id: 7 },
      tags: [ "tasks" ]
    )
  end

  it "converts payloads that respond to to_h" do
    payload = instance_double("EventPayload", to_h: { duration_ms: 125 })
    event = {
      name: "request.completed",
      payload: payload,
      context: {},
      tags: []
    }

    subscriber.emit(event)

    expect(logger).to have_received(:info).with(
      hash_including(payload: { duration_ms: 125 })
    )
  end

  it "wraps scalar payloads in a value field" do
    event = {
      name: "job.completed",
      payload: "success",
      context: {},
      tags: []
    }

    subscriber.emit(event)

    expect(logger).to have_received(:info).with(
      hash_including(payload: { value: "success" })
    )
  end
end
