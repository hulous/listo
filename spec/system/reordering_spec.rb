require "rails_helper"

RSpec.describe "Task reordering", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user, password: "password", password_confirmation: "password") }
  let(:list) { create(:list, owner: user) }

  before { login_as(user, scope: :user) }

  it "reorders tasks through drag and drop" do
    first = create(:task, list: list, title: "First", position: 1)
    second = create(:task, list: list, title: "Second", position: 2)

    visit list_path(list)

    page.execute_script(<<~JAVASCRIPT)
      const source = document.querySelector("#task_#{first.id}");
      const target = document.querySelector("#task_#{second.id}");
      const dataTransfer = new DataTransfer();

      source.dispatchEvent(new DragEvent("dragstart", {
        bubbles: true,
        dataTransfer
      }));
      target.dispatchEvent(new DragEvent("dragover", {
        bubbles: true,
        dataTransfer,
        clientY: target.getBoundingClientRect().bottom
      }));
      target.dispatchEvent(new DragEvent("drop", {
        bubbles: true,
        dataTransfer,
        clientY: target.getBoundingClientRect().bottom
      }));
      source.dispatchEvent(new DragEvent("dragend", {
        bubbles: true,
        dataTransfer
      }));
    JAVASCRIPT

    expect(page).to have_css("#task_#{second.id} + turbo-frame#task_#{first.id}")
  end
end
