class Task < ApplicationRecord
  belongs_to :list, touch: true

  enum :priority, {
    low: 0,
    normal: 1,
    high: 2
  }, default: :normal, validate: true

  normalizes :title, with: ->(title) { title.squish }
  normalizes :notes, with: ->(notes) { notes.strip.presence }

  validates :title, presence: true, length: { maximum: 200 }
  validates :notes, length: { maximum: 5_000 }

  before_save :sync_completed_at, if: :will_save_change_to_completed?

  scope :incomplete, -> { where(completed: false) }
  scope :done, -> { where(completed: true) }
  scope :ordered, -> {
    order(:completed, priority: :desc).
    order(Arel.sql("due_on ASC NULLS LAST"), :id)
  }

  def toggle_completion!
    update!(completed: !completed)
  end

  def overdue?(today = Date.current)
    !completed && \
      due_on.present? &&
      due_on < today
  end

  private

  def sync_completed_at
    self.completed_at = completed ? Time.current : nil
  end
end
