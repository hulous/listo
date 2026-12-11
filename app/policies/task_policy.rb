# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  def create?
    list_policy.manage_tasks?
  end

  def update?
    list_policy.manage_tasks?
  end

  def toggle?
    list_policy.manage_tasks?
  end

  def destroy?
    list_policy.manage_tasks?
  end

  def move?
    list_policy.manage_tasks?
  end

  # Tasks visible to the user: those of lists they can see.
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(list_id: ListPolicy::Scope.new(user, List).resolve.select(:id))
    end
  end

  private

  def list_policy
    @list_policy ||= ListPolicy.new(user, record.list)
  end
end
