FactoryBot.define do
  factory :list do
    association :owner, factory: :user
    name { FFaker::Lorem.word }
  end
end
