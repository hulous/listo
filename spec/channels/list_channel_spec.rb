require "rails_helper"

RSpec.describe ListChannel, type: :channel do
  let(:user) { create(:user) }
  let(:list) { create(:list, owner: user) }

  it "subscribes owners to their list stream" do
    stub_connection(current_user: user)

    subscribe(list_id: list.id)

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(list)
  end

  it "rejects users without access to the list" do
    stub_connection(current_user: create(:user))

    subscribe(list_id: list.id)

    expect(subscription).to be_rejected
  end

  it "rejects subscriptions for missing lists" do
    stub_connection(current_user: user)

    subscribe(list_id: -1)

    expect(subscription).to be_rejected
  end
end
