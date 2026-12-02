FactoryBot.define do
  factory :task do
    association :list
    title { FFaker::Lorem.sentence(3).chomp(".") }
    notes { FFaker::Lorem.sentence(8) }
    due_on { Date.current }
    priority { :normal }
    completed { false }
    completed_at { nil }
  end
end
