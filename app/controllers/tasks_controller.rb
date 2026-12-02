class TasksController < ApplicationController
  before_action :set_list
  before_action :set_task, only: %i[edit update toggle destroy]

  def create
    @task = authorize(@list.tasks.build(task_params))

    if @task.save
      redirect_to(@list, notice: "Task was successfully created.")

      return
    end

    redirect_to(@list, alert: @task.errors.full_messages.to_sentence)
  end

  def edit; end

  def update
    if @task.update(task_params)
      redirect_to(@list, notice: "Task was successfully updated.")
      return
    end

    render(:edit, status: :unprocessable_entity)
  end

  def toggle
    @task.toggle_completion!

    redirect_to(@list, notice: "Task status was successfully updated.")
  end

  def destroy
    @task.destroy!

    redirect_to(@list, notice: "Task was successfully deleted.")
  end

  private

  def set_list
    @list = policy_scope(List).find(params[:list_id])
  end

  def set_task
    @task = authorize(@list.tasks.find(params[:id]))
  end

  def task_params
    params.expect(task: [ :title, :notes, :due_on, :priority ])
  end
end
