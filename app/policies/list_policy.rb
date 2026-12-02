# frozen_string_literal: true

class ListPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner?
  end

  def create?
    true
  end

  def update?
    owner?
  end

  def destroy?
    owner?
  end

  def manage_tasks?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(owner: user)
    end
  end

  private

  def owner?
    record.owner == user
  end
end
