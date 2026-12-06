# Runs once a day (config/recurring.yml) and emails every user who has open
# tasks due tomorrow. Each email is its own job, so one failure doesn't stop the rest.
class DueTomorrowRemindersJob < ApplicationJob
  queue_as :default

  def perform(date = Date.tomorrow)
    date = Date.parse(date.to_s)

    User.with_reminders.find_each do |user|
      next unless user.remindable_tasks(date).exists?
      next unless user.claim_reminder_for!(Date.current)

      ReminderMailer.with(user: user, date: date.iso8601).due_tomorrow.deliver_later
    end
  end
end
