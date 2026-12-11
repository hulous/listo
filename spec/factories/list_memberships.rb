FactoryBot.define do
  factory :list_membership do
    association :list
    association :user
    role { :viewer }
  end
end
