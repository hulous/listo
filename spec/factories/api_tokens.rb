FactoryBot.define do
  factory :api_token do
    user { nil }
    name { "MyString" }
    token_digest { "MyString" }
    last_used_at { "2026-12-06 17:34:59" }
  end
end
