require "rails_helper"

RSpec.describe ReminderMailer, type: :mailer do
  describe "due_tomorrow" do
    let(:user) { create(:user) }
    let!(:task) { create(:task, list: create(:list, owner: user), due_on: Date.current + 1.day) }
    let(:mail) { ReminderMailer.with(user: user, date: (Date.current + 1.day).to_s).due_tomorrow }

    it "renders the headers" do
      expect(mail.subject).to eq("1 task due tomorrow")
      expect(mail.to).to eq([ user.email ])
      expect(mail.from).to eq([ "no-reply@listo.local" ])
    end

    it "renders the body" do
      expect(mail.body.encoded).to include(task.title)
    end

    it "does not deliver mail when no tasks remain" do
      task.destroy!

      expect(mail.message).to be_a(ActionMailer::Base::NullMail)
    end
  end
end
