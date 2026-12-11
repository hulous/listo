class ListsController < ApplicationController
  before_action :set_list, only: %i[show edit update destroy]

  def index
    authorize(List)
    lists = policy_scope(List).alphabetical.includes(:owner).strict_loading
    @owner_list = lists.select { |list| list.owner_id == current_user.id }
    @shared_lists = lists.reject { |list| list.owner_id == current_user.id }
  end

  def show
    authorize(@list, :show?)
    @filter = TaskFilterService.from_params(params)

    # strict_loading: any association not preloaded here raises in tests (N+1 guard).
    tasks = @filter.call(@list.tasks.ordered).includes(:tags).strict_loading
    @pagination = PaginatorService.new(tasks, page: params[:page])

    @tasks = @pagination.records
    @tags = @list.tags.alphabetical
    @new_task = Task.new(list: @list)
    @my_membership = @list.memberships.find_by(user: current_user)
  end

  def new
    @list = authorize(List.new)
  end

  def create
    list  = current_user.owned_lists.build(list_params)
    @list = authorize(list)

    if @list.save
      redirect_to(@list, notice: "List was successfully created.")

      return
    end

    render(:new, status: :unprocessable_content)
  end

  def edit
    authorize(@list, :update?)
  end

  def update
    authorize(@list, :update?)
    if @list.update(list_params)
      redirect_to(@list, notice: "List was successfully updated.")

      return
    end

    render(:edit, status: :unprocessable_content)
  end

  def destroy
    authorize(@list, :destroy?)
    @list.destroy!

    redirect_to(lists_path, notice: "List was successfully deleted.")
  end

  private

  def find_list
    policy_scope(List).find(params[:id])
  end

  def set_list
    @list = authorize(find_list)
  end

  def list_params
    params.expect(list: [ :name ])
  end
end
