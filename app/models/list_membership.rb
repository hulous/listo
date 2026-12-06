class ListMembership < ApplicationRecord
  belongs_to :list
  belongs_to :user, optional: true

  enum :role, {
    viewer: 0,
    editor: 1,
  }, default: :viewer, validate: true

  # A member promoted to editor sees the task form appear without reloading.
  broadcasts_refreshes_to(:list)

  attribute :email, :string

  before_validation :find_user_by_email, if: -> { email.present? && user_id.nil? }

  validate :user_must_exist
  validate :user_is_not_the_owner

  validates :user, uniqueness: { scope: :list_id, message: :already_member }, if: :user

  private

  def find_user_by_email
    self.user = User.find_by(email: email.strip.downcase)
  end

  def user_must_exist
    errors.add(:email, :unknown_user) if user.nil?
  end

  def user_is_not_the_owner
    errors.add(:email, :is_owner) if user && list && user_id == list.owner_id
  end
end
