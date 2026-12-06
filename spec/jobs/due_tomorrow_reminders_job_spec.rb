require 'rails_helper'

RSpec.describe DueTomorrowRemindersJob, type: :job do
  let(:date) { Date.new(2026, 12, 7) }
  let(:user) { instance_double(User) }
  let(:mailer) { instance_double("ReminderMailer", due_tomorrow: delivered_mail) }
  let(:delivered_mail) { instance_double("ReminderDelivery", deliver_later: true) }

  before do
    stub_const("ReminderMailer", class_double("ReminderMailer").as_stubbed_const)
    allow(User).to receive(:with_reminders).and_return(user_relation)
    allow(user_relation).to receive(:find_each).and_yield(user)
    allow(user).to receive(:remindable_tasks).with(date).and_return(task_relation)
    allow(user).to receive(:claim_reminder_for!).with(Date.current).and_return(true)
    allow(ReminderMailer).to receive(:with).and_return(mailer)
  end

  let(:user_relation) { instance_double("UserRelation") }
  let(:task_relation) { instance_double("TaskRelation", exists?: true) }

  it "sends a reminder for users with tasks due on the requested date" do
    described_class.perform_now(date.to_s)

    expect(user).to have_received(:remindable_tasks).with(date)
    expect(user).to have_received(:claim_reminder_for!).with(Date.current)
    expect(ReminderMailer).to have_received(:with).with(user: user, date: date.iso8601)
    expect(mailer).to have_received(:due_tomorrow)
    expect(delivered_mail).to have_received(:deliver_later)
  end

  it "parses a date string before querying tasks" do
    described_class.perform_now("2026-12-07")

    expect(user).to have_received(:remindable_tasks).with(date)
  end

  it "does not claim or send when the user has no tasks due" do
    allow(task_relation).to receive(:exists?).and_return(false)

    described_class.perform_now(date)

    expect(user).not_to have_received(:claim_reminder_for!)
    expect(ReminderMailer).not_to have_received(:with)
  end

  it "does not send when another run already claimed the reminder" do
    allow(user).to receive(:claim_reminder_for!).with(Date.current).and_return(false)

    described_class.perform_now(date)

    expect(ReminderMailer).not_to have_received(:with)
  end
end
