class ApiTokenPolicy < ApplicationPolicy
  def index?
    true
  end

  def create?
    record.user_id == user.id
  end

  def destroy?
    record.user_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end
end
