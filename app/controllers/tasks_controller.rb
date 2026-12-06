class TasksController < ApplicationController
  before_action :set_list
  before_action :set_task, only: %i[edit update toggle move destroy]

  def create
    @task = authorize(@list.tasks.build(task_params))

    if @task.save
      respond_to do |format|
        format.html { redirect_to(@list, notice: t("tasks.flash.created")) }
        format.turbo_stream { @new_task = @list.tasks.build }
      end
    else
      redirect_to(@list, alert: @task.errors.full_messages.to_sentence)
    end
  end

  def edit; end

  def update
    if @task.update(task_params)
      respond_to do |format|
        format.html { redirect_to(@list, notice: t("tasks.flash.updated")) }
        format.turbo_stream
      end
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  def toggle
    @task.toggle_completion!

    redirect_to(@list, notice: t("tasks.flash.toggled"))
  end

  def move
    case params[:direction]
      when "up"   then @task.move_by!(-1)
      when "down" then @task.move_by!(1)
      else
        @task.move_to!(params.require(:position).to_i - 1)
    end
    @list.broadcast_refresh

    respond_to do |format|
      format.html { redirect_to(@list, status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  def destroy
    @task.destroy!

    respond_to do |format|
      format.html { redirect_to(@list, notice: t("tasks.flash.deleted")) }
      format.turbo_stream
    end
  end

  private

  def set_list
    @list = policy_scope(List).find(params[:list_id])
  end

  def set_task
    @task = authorize(@list.tasks.find(params[:id]))
  end

  def task_params
    params.expect(task: [ :title, :notes, :due_on, :priority, :tag_list ])
  end
end
