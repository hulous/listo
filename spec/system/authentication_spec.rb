require "rails_helper"

RSpec.describe "Authentication", type: :system do
  it "allows a visitor to register" do
    visit root_path
    click_link "Sign up"

    fill_in "Email", with: "new-user@example.com"
    fill_in "Password", with: "password"
    fill_in "Password confirmation", with: "password"
    click_button "Sign up"

    expect(page).to have_text("new-user@example.com")
    expect(page).to have_button("Sign out")
  end

  it "allows a registered user to sign in" do
    user = create(:user, email: "member@example.com", password: "password")

    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"

    expect(page).to have_text(user.email)
    expect(page).to have_button("Sign out")
  end

  it "rejects invalid credentials" do
    create(:user, email: "member@example.com", password: "password")

    visit new_user_session_path(locale: :en)
    fill_in "Email", with: "member@example.com"
    fill_in "Password", with: "incorrect"
    click_button "Log in"

    expect(page).to have_text("Invalid email address or password.")
    expect(page).to have_link("Sign in")
  end

  it "allows a signed-in user to sign out" do
    user = create(:user, email: "member@example.com", password: "password")

    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_button "Log in"
    click_button "Sign out"

    expect(page).to have_link("Sign in")
    expect(page).to have_link("Sign up")
  end
end
