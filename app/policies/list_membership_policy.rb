# frozen_string_literal: true

class ListMembershipPolicy < ApplicationPolicy
  def create?
    ListPolicy.new(user, record.list).share?
  end

  def update?
    create?
  end

  def destroy?
    create? || record.user_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:list).where(lists: { owner_id: user.id })
    end
  end
end
