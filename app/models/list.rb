class List < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :owned_lists

  normalizes :name, presence: true, length: { maximum: 100 }, uniqueness: { scope: :owner_id, case_sensitive: true }

  scope :alphabetical, -> { order(:name) }
end
