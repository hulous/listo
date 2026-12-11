require "rails_helper"

RSpec.describe "Home page", type: :system do
  it "greets the visitor" do
    visit root_path

    expect(page).to have_css("h1", text: "Listo")
  end

  it "loads the javascript entry point without errors", js: true do
    visit root_path

    expect(page).to have_css("h1", text: "Listo")
    expect(page.evaluate_script("typeof Turbo")).to eq("object")
  end
end
