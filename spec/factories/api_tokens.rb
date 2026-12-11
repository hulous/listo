FactoryBot.define do
  factory :api_token do
    association :user
    sequence(:name) { |n| "API token #{n}" }
  end
end
