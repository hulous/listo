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

  before_create :assign_position
  before_save :sync_completed_at, if: :will_save_change_to_completed?

  scope :incomplete, -> { where(completed: false) }
  scope :done,       -> { where(completed: true) }
  scope :ordered,    -> { order(:completed, priority: :desc, position: :asc, id: :asc) }

  def toggle_completion!
    update!(completed: !completed)
  end

  def overdue?(today = Date.current)
    !completed && \
      due_on.present? &&
      due_on < today
  end

  # Move the task to a 0-based index in the list's displayed order and
  #     renumber every tasks of the list 1..n in a single update sql request
  def move_to!(index)
    transaction do
      list.lock! # serialize concurrent reorders of the same list

      ids = list.tasks.ordered.ids
      ids.delete(id)
      ids.insert(index.to_i.clamp(0, ids.size), id)

      # Free the unique positions before assigning the reordered sequence.
      list.tasks.update_all("position = -position")

      new_positions = Arel::Nodes::Case.new(Task.arel_table[:id])
      ids.each_with_index { |task_id, index| new_positions.when(task_id).then(index + 1) }
      list.tasks.where(id: ids).update_all(position: new_positions, updated_at: Time.current)
    end

    list.touch
    reload
  end

  def move_by!(offset)
    current_index = list.tasks.ordered.ids.index(id)
    raise ActiveRecord::RecordNotFound unless current_index

    move_to!(current_index + offset)
  end

  private

  def assign_position
    self.position ||= (list.tasks.maximum(:position) || 0) + 1
  end

  def sync_completed_at
    self.completed_at = completed ? Time.current : nil
  end
end
