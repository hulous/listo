class Tag < ApplicationRecord
  belongs_to :list

  has_many :taggings, dependent: :delete_all
  has_many :tasks, through: :taggings

  normalizes :name, with: ->(name) { name.squish.downcase }

  validates :name, presence: true, length: { maximum: 30 }

  scope :alphabetical, -> { order(:name) }
end
