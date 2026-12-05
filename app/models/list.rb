class List < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :owned_lists
  has_many :tasks, dependent: :delete_all
  has_many :tags,  dependent: :delete_all

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, length: { maximum: 100 }, uniqueness: { scope: :owner_id, case_sensitive: true }

  scope :alphabetical, -> { order(:name) }
end
