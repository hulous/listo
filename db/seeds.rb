# Demo data for development: bin/rails db:seed (safe to run several times).
# bin/ci also runs it in the test environment to make sure it keeps working.
return if Rails.env.production?

ada = User.find_or_create_by!(email: "ada@example.com") do |user|
  user.password = "correct horse battery"
end

grace = User.find_or_create_by!(email: "grace@example.com") do |user|
  user.password = "correct horse battery"
  user.locale = "fr"
end

groceries = ada.owned_lists.find_or_create_by!(name: "Groceries")
if groceries.tasks.none?
  groceries.tasks.create!(title: "Milk", priority: :high, tag_list: "dairy")
  groceries.tasks.create!(title: "Sourdough bread", due_on: Date.tomorrow, tag_list: "bakery")
  groceries.tasks.create!(title: "Oranges", notes: "The juicy ones", tag_list: "fruit")
end
groceries.memberships.find_or_create_by!(user: grace) { |m| m.role = :editor }

work = ada.owned_lists.find_or_create_by!(name: "Work")
if work.tasks.none?
  work.tasks.create!(title: "Prepare the quarterly review", due_on: Date.current + 3, priority: :high)
  work.tasks.create!(title: "Book the team offsite", completed: true)
end

puts "Seeded: sign in as ada@example.com or grace@example.com, password \"correct horse battery\"."
