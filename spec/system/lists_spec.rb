require "rails_helper"

RSpec.describe "Lists", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user, password: "password", password_confirmation: "password") }

  before { login_as(user, scope: :user) }

  it "shows the empty state" do
    visit lists_path

    expect(page).to have_css("h1", text: "Lists")
    expect(page).to have_css("h2", text: "No lists yet")
    expect(page).to have_link("Create a list", href: new_list_path)
    expect(page).to have_css(".side-menu h2", text: "Lists")
    expect(page).to have_link("All lists", href: lists_path)
  end

  it "provides direct links to accessible lists in the navbar" do
    list = create(:list, owner: user, name: "Weekend errands")

    visit list_path(list)

    expect(page).to have_link("Weekend errands", href: list_path(list))
    expect(page).to have_link("New list", href: new_list_path)
  end

  it "creates a list" do
    visit lists_path
    within(".side-menu") { click_link "New list" }
    fill_in "Name", with: "Weekend errands"
    click_button "Create List"

    expect(page).to have_css("h1", text: "Weekend errands")
    expect(page).to have_text("List was successfully created.")
  end

  it "edits a list" do
    list = create(:list, owner: user, name: "Old name")

    visit list_path(list)
    click_link "Edit"
    fill_in "Name", with: "Updated name"
    click_button "Update List"

    expect(page).to have_css("h1", text: "Updated name")
    expect(page).to have_text("List was successfully updated.")
  end

  it "deletes a list" do
    list = create(:list, owner: user, name: "Temporary list")

    visit list_path(list)
    accept_alert("Delete this list?") do
      click_button "Delete"
    end

    expect(page).to have_current_path(lists_path)
    expect(page).to have_text("List was successfully deleted.")
    expect(page).not_to have_text("Temporary list")
  end
end
