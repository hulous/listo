require "rails_helper"

RSpec.describe "Error pages", type: :request do
  it "renders a translated 404 page, inside the layout, for a forbidden action" do
    user = create(:user, locale: "fr")
    list = create(:list_membership, user: user).list # viewer
    sign_in user

    get edit_list_path(list)

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("Cette page n’existe pas", 'class="navbar"')
  end

  it "returns an empty 404 response for non-HTML requests" do
    user = create(:user)
    list = create(:list_membership, user: user).list
    sign_in user

    get edit_list_path(list), as: :json

    expect(response).to have_http_status(:not_found)
    expect(response.body).to be_empty
  end

  it "ships a static 404 page for errors raised outside controllers" do
    page = Rails.public_path.join("404.html").read

    expect(page).to include("This page doesn't exist")
  end

  it "ships a static 500 page that needs no Rails to render" do
    page = Rails.public_path.join("500.html").read

    expect(page).to include("Something went wrong")
    expect(page).not_to include("<%")
  end
end
