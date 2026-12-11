require "rails_helper"

RSpec.describe "Tasks", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user, password: "password", password_confirmation: "password") }
  let(:list) { create(:list, owner: user) }

  before { login_as(user, scope: :user) }

  it "creates a task from a list" do
    visit list_path(list)

    fill_in "Title", with: "Buy groceries"
    fill_in "Notes", with: "Remember the milk"
    click_button "Create Task"

    expect(page).to have_css(".task__title", text: "Buy groceries")
    expect(page).to have_text("Remember the milk")
  end

  it "edits a task" do
    task = create(:task, list: list, title: "Old task")

    visit edit_list_task_path(list, task)
    fill_in "Title", with: "Updated task"
    click_button "Update Task"

    visit list_path(list)
    expect(page).to have_css(".task__title", text: "Updated task")
  end

  it "toggles a task complete" do
    task = create(:task, list: list, title: "Finish report")

    visit list_path(list)
    within "#task_#{task.id}" do
      find("button.task__toggle").click
    end

    visit list_path(list)
    expect(page).to have_css("#task_#{task.id} article.task--completed")
    expect(page).to have_text("✓")
  end

  it "deletes a task" do
    task = create(:task, list: list, title: "Temporary task")

    visit list_path(list)
    within "#task_#{task.id}" do
      click_button "Delete"
    end

    expect(page).not_to have_css("#task_#{task.id}")
    expect(page).not_to have_text("Temporary task")
  end

  it "shows the empty state when a list has no tasks" do
    visit list_path(list)

    expect(page).to have_css(".tasks .empty-state")
    expect(page).not_to have_css(".task")
  end

  it "renders task metadata and visual states" do
    create(
      :task,
      list: list,
      title: "Overdue completed task",
      priority: :high,
      due_on: Date.current - 1.day,
      completed: true
    )
    create(
      :task,
      list: list,
      title: "Overdue task",
      due_on: Date.current - 1.day
    )

    visit list_path(list)

    expect(page).to have_css(".task--completed .task__title", text: "Overdue completed task")
    expect(page).to have_css(".task--completed .badge--high", text: "High")
    expect(page).to have_css(".task--overdue .task__due")
    expect(page).to have_css(".task__toggle[aria-label*='Overdue task']")
  end

  it "marks manageable tasks as draggable" do
    task = create(:task, list: list)

    visit list_path(list)

    expect(page).to have_css(
      "#task_#{task.id}[draggable='true'][data-sortable-target='item']"
    )
    expect(page).to have_css("#task_#{task.id} .task", style: /cursor:\s*grab/)
  end

end
