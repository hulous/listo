# Builds and applies the filters used on a list page.
class TaskFilterService
  include ActiveModel::Model
  include ActiveModel::Attributes

  STATUSES = %w[all open done].freeze
  DUE_OPTIONS = %w[any overdue today week none].freeze

  attribute :q, :string
  attribute :tag, :string
  attribute :status, :string, default: "all"
  attribute :due, :string, default: "any"

  def self.from_params(params)
    new(
      params.permit(filter: %i[q tag status due]).fetch(:filter, {})
    )
  end

  def self.call(scope, params, today: Date.current)
    from_params(params).call(scope, today:)
  end

  def call(scope, today: Date.current)
    scope = scope.search(q) if q.present?
    scope = scope.tagged_with(tag) if tag.present?
    scope = apply_status(scope)

    apply_due(scope, today)
  end

  def active?
    q.present? ||
      tag.present? ||
      status != "all" ||
      due != "any"
  end

  def to_params
    {
      q: q.presence,
      tag: tag.presence,
      status: (status unless status == "all"),
      due: (due unless due == "any")
    }.compact
  end

  private

  def apply_status(scope)
    case status
    when "open" then scope.incomplete
    when "done" then scope.done
    else scope
    end
  end

  def apply_due(scope, today)
    case due
    when "overdue" then scope.incomplete.where(due_on: ...today)
    when "today" then scope.where(due_on: today)
    when "week" then scope.where(due_on: today..today.end_of_week)
    when "none" then scope.where(due_on: nil)
    else scope
    end
  end
end
