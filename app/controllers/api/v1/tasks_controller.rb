class Api::V1::TasksController < Api::V1::BaseController
  before_action :set_list
  before_action :set_task, only: %i[show update destroy]

  # GET /api/v1/lists/:list_id/tasks?filter[status]=open&filter[q]=milk&page=2
  def index
    scope = TaskFilterService.from_params(params).call(policy_scope(@list.tasks).ordered)
    @tasks = paginate(scope.includes(:tags).strict_loading)
  end

  # GET /api/v1/lists/:list_id/tasks/:id
  def show; end

  # POST /api/v1/lists/:list_id/tasks
  def create
    @task = authorize @list.tasks.build(task_params)
    @task.save!

    render(
      :show,
      status: :created,
      location: api_v1_list_task_url(@list, @task)
    )
  end

  # PATCH /api/v1/lists/:list_id/tasks/:id
  def update
    authorize @task, :update?
    @task.update!(task_params)

    render(:show)
  end

  # DELETE /api/v1/lists/:list_id/tasks/:id
  def destroy
    authorize @task
    @task.destroy!

    head(:no_content)
  end

  private

  def set_list
    @list = policy_scope(List).find(params[:list_id])
  end

  # Reading a task only requires seeing its list.
  def set_task
    @task = @list.tasks.find(params[:id])
    authorize @list, :show? if action_name == "show"
  end

  def task_params
    params.expect(task: [ :title, :notes, :due_on, :priority, :completed, :tag_list ])
  end
end
