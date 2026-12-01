FactoryBot.define do
  factory :user do
    email { FFaker::Internet.unique.email }
    password { "password" }
  end
end
