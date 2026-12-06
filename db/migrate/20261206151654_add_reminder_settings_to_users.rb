class AddReminderSettingsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column(:users, :reminders_enabled, :boolean, null: false, default: true)
    add_column(:users, :last_reminder_on, :date)
  end
end
