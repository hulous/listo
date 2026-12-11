# Usage:
#   it_behaves_like "an endpoint", as: :viewer, expect: :not_found do
#     let(:perform) { -> { patch list_path(list), params: { list: { name: "x" } } } }
#   end
RSpec.shared_examples "an endpoint" do |as:, expect:|
  it "answers #{expect} to #{as}" do
    sign_in users.fetch(as)
    perform.call
    expect(response).to have_http_status(expect)
  end
end
