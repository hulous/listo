class Task < ApplicationRecord
  after_create_commit :broadcast_list_refresh
  after_update_commit :broadcast_list_refresh
  after_destroy_commit :broadcast_list_refresh

  belongs_to :list, touch: true

  has_many :taggings, dependent: :delete_all
  has_many :tags, through: :taggings

  enum :priority, {
    low: 0,
    normal: 1,
    high: 2
  }, default: :normal, validate: true

  normalizes :title, with: ->(title) { title.squish }
  normalizes :notes, with: ->(notes) { notes.strip.presence }

  validates :title, presence: true, length: { maximum: 200 }
  validates :notes, length: { maximum: 5_000 }

  validate :tag_names_are_valid

  before_create :assign_position
  before_save :sync_completed_at, if: :will_save_change_to_completed?

  after_save :save_tag_names, if: -> { @tag_names }

  scope :incomplete,  -> { where(completed: false) }
  scope :done,        -> { where(completed: true) }
  scope :ordered,     -> { order(:completed, priority: :desc, position: :asc, id: :asc) }
  scope :tagged_with, ->(name) { where(id: Tagging.joins(:tag).where(tags: { name: name.to_s.downcase }).select(:task_id)) }
  scope :search,      ->(query) { where("task.searchable @@websearch_to_tsquery('simple', ?)", query) }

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

  # Tags as a comma separated string, for the form field.
  def tag_list
    (@tag_names || tags.map(&:name)).join(", ")
  end

  def tag_list=(value)
    @tag_names = value.to_s.split(",").map{ |name| name.squish.downcase }.compact_blank.uniq
  end

  private

  def broadcast_list_refresh
    broadcast_refresh_to list
  end

  def assign_position
    self.position ||= (list.tasks.maximum(:position) || 0) + 1
  end

  def sync_completed_at
    self.completed_at = completed ? Time.current : nil
  end

  def tag_names_are_valid
    return unless @tag_names

    errors.add(:tag_list, :too_many, count: 10)     if @tag_names.size > 10
    errors.add(:tag_list, :too_long_tag, count: 30) if @tag_names.any? { |name| name.length > 30 }
  end

  # Find or create each tag in the list, then make the task's tags match exactly.
  # create_or_find_by relies on the unique index, so two requests creating
  # the same new tag at the same time cannot produce duplicates.
  def save_tag_names
    self.tags = @tag_names.map { |name| list.tags.create_or_find_by!(name: name) }

    @tag_names = nil
  end
end
