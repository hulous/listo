FactoryBot.define do
  factory :tag do
    association :list
    name { FFaker::Lorem.word }
  end
end
