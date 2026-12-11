class MembershipsController < ApplicationController
  before_action :set_list
  before_action :authorize_membership_management, only: %i[create update]
  before_action :set_membership, only: %i[update destroy]

  def index
    authorize(@list, :share?)

    @memberships = policy_scope(@list.memberships).includes(:user).order(:created_at)
    @membership = @list.memberships.build
  end

  def create
    membership = authorize(@list.memberships.build(membership_params))

    Rails.event.notify("list.shared", list_id: @list.id, member_id: membership.user_id, role: membership.role)

    if membership.save
      redirect_to(list_path(@list), notice: t(".shared"))

      return
    end

    @memberships = policy_scope(@list.memberships).includes(:user).order(:created_at)
    render(:index, status: :unprocessable_content)
  end

  def update
    authorize(@membership, :update?)
    @membership.update!(role: params.expect(membership: [ :role ])[:role])

    redirect_to(list_path(@list), notice: t(".updated"))
  end

  def destroy
    authorize(@membership, :destroy?)
    @membership.destroy!

    if @membership.user == current_user
      redirect_to(lists_path, notice: t(".left", list: @list.name), status: :see_other)

      return
    end

    redirect_to(list_path(@list), notice: t(".removed"), status: :see_other)
  end

  private

  def set_list
    @list = policy_scope(List).find(params[:list_id])
  end

  def authorize_membership_management
    authorize @list, :manage_members?
  end

  def set_membership
    @membership = @list.memberships.find(params[:id])
  end

  def membership_params
    params.expect(membership: [ :email, :role ])
  end
end
