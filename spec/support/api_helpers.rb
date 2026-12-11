module ApiHelpers
  def auth_headers(user)
    {
      "Authorization" => "Bearer #{create(:api_token, user: user).raw_token}"
    }
  end

  def json
    response.parsed_body
  end
end

RSpec.configure do |config|
  config.include ApiHelpers, type: :request
end
