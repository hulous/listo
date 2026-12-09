class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise \
    :database_authenticatable,
    :registerable,
    :recoverable,
    :rememberable,
    :validatable

  has_many :owned_lists, class_name: "List", foreign_key: :owner_id, inverse_of: :owner, dependent: :destroy
  has_many :list_memberships, dependent: :delete_all
  has_many :shared_lists, through: :list_memberships, source: :list
  has_many :api_tokens, dependent: :delete_all

  # Signed token for the one click unsubscribe link in reminder emails.
  # It has no expiry date but stops working as soon as reminders_enabled changes.
  generates_token_for(:unsubscribe) { reminders_enabled }

  validates :locale, inclusion: { in: ->(_) { I18n.available_locales.map(&:to_s) } }

  scope :with_reminders, -> { where(reminders_enabled: true) }

  # Open tasks due on 'date' in lists this user owns or edits (viewer only read).
  def remindable_tasks(date)
    editable_list_ids = list_memberships.editor.select(:list_id)

    Task.
      incomplete.
      where(due_on: date, list_id: owned_lists.select(:id)).
      or(
        Task.
          incomplete.
          where(due_on: date, list_id: editable_list_ids)
      )
  end

  # Automatically records that today's reminder is being sent.
  # Returns false if another run already claimed it, so a job retried or run twice sends one email.
  def claim_reminder_for!(date)
    User.
      where(id: id).
      where("last_reminder_on IS NULL OR last_reminder_on < ?", date).
      update_all(last_reminder_on: date) == 1
  end
end
