# frozen_string_literal: true

class ListPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    role.present?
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

  def share?
    owner?
  end

  def manage_tasks?
    owner? || editor?
  end

  def manage_members?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      shared_ids = ListMembership.where(user: user).select(:list_id)

      scope.where(owner: user).or(scope.where(id: shared_ids))
    end
  end

  private

  def owner?
    role == :owner
  end

  def editor?
    role == :editor
  end

  def role
    return @role if defined?(@role)

    @role = record.role_for(user)
  end
end
