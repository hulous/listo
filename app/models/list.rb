class List < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :owned_lists

  has_many :tasks, dependent: :delete_all
  has_many :tags,  dependent: :delete_all
  has_many :memberships, class_name: "ListMembership", dependent: :delete_all
  has_many :members,  through: :memberships, source: :user
  after_update_commit { broadcast_refresh_to self }
  after_destroy_commit { broadcast_refresh_to self }

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, length: { maximum: 100 }, uniqueness: { scope: :owner_id, case_sensitive: true }

  scope :alphabetical, -> { order(:name) }

  def role_for(user)
    return if user.nil?
    return :owner if owner_id == user.id

    memberships.find_by(user: user)&.role&.to_sym
  end
end
