# Preview at http://localhost:3000/rails/mailers/reminder_mailer/due_tomorrow
class ReminderMailerPreview < ActionMailer::Preview
  def due_tomorrow
    user = User.joins(:owned_lists).first || User.first
    ReminderMailer.with(user: user, date: Date.tomorrow.iso8601).due_tomorrow
  end
end
