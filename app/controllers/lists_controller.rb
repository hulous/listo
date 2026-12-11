class ListsController < ApplicationController
  before_action :set_list, only: %i[show edit update destroy]

  def index
    authorize List
    @lists = policy_scope(List).alphabetical
  end

  def show
    @filter = TaskFilter.from_params(params)
    @pagination = Paginator.new(
      @filter.apply(@list.tasks.ordered).includes(:tags),
      page: params[:page]
    )

    @tasks = @pagination.records
    @tags = @list.tags.alphabetical
    @new_task = Task.new(list: @list)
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

  def edit; end

  def update
    if @list.update(list_params)
      redirect_to(@list, notice: "List was successfully updated.")

      return
    end

    render(:edit, status: :unprocessable_content)
  end

  def destroy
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
