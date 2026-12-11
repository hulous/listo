require "rails_helper"

RSpec.describe "English translations" do
  around do |example|
    I18n.with_locale(:en, &example)
  end

  it "defines the date and time formats" do
    date = Date.new(2026, 12, 8)
    time = Time.zone.local(2026, 12, 8, 20, 33)

    expect(I18n.t("date.formats.default")).to eq("%m/%d/%Y")
    expect(I18n.t("date.formats.short")).to eq("%b %d")
    expect(I18n.t("date.formats.long")).to eq("%B %-d, %Y")
    expect(I18n.l(date, format: :default)).to eq("12/08/2026")
    expect(I18n.l(date, format: :short)).to eq("Dec 08")
    expect(I18n.l(date, format: :long)).to eq("December 8, 2026")
    expect(I18n.l(time, format: :default)).to eq("12/08/2026 20:33")
    expect(I18n.l(time, format: :short)).to eq("Dec 08 20:33")
    expect(I18n.l(time, format: :long)).to eq("December 8, 2026 at 20:33")
  end

  it "defines English month names and abbreviations" do
    expect(I18n.t("date.month_names")).to eq(
      [ nil, "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December" ]
    )
    expect(I18n.t("date.abbr_month_names")).to eq(
      [ nil, "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" ]
    )
  end

  it "defines form helper translations" do
    expect(I18n.t("helpers.submit.create")).to eq("Create")
    expect(I18n.t("helpers.submit.update")).to eq("Update")
    expect(I18n.t("helpers.submit.list.create")).to eq("Create List")
    expect(I18n.t("helpers.submit.list.update")).to eq("Update List")
    expect(I18n.t("helpers.submit.task.create")).to eq("Create Task")
    expect(I18n.t("helpers.submit.task.update")).to eq("Update Task")
    expect(I18n.t("helpers.select.prompt")).to eq("Please select")
  end

  it "defines Active Record labels and validation messages" do
    expect(I18n.t("activerecord.attributes.list.name")).to eq("Name")
    expect(I18n.t("activerecord.attributes.task").deep_stringify_keys).to include(
      "title" => "Title",
      "notes" => "Notes",
      "due_on" => "Due date",
      "tag_list" => "Tags",
      "priority" => { "high" => "High", "low" => "Low", "normal" => "Normal" }
    )
    expect(I18n.t("activerecord.attributes.api_token").deep_stringify_keys).to include(
      "name" => "Name",
      "created_at" => "Created",
      "last_used_at" => "Last used"
    )
    expect(I18n.t("activerecord.attributes.user").deep_stringify_keys).to include(
      "email" => "Email address",
      "password" => "Password",
      "password_confirmation" => "Password confirmation",
      "remember_me" => "Remember me",
      "locale" => "Language",
      "reminders_enabled" => "Receive reminder emails"
    )
    expect(I18n.t("activerecord.errors.models.list.attributes.name.blank")).to eq("can't be blank")
    expect(I18n.t("activerecord.errors.models.task.attributes.title.blank")).to eq("can't be blank")
  end

  it "defines the home page and shared navigation copy" do
    expect(I18n.t("pages.home").deep_stringify_keys).to include(
      "title" => "Listo",
      "heading" => "Listo",
      "tagline" => "Your todo lists, shared and in sync.",
      "create_account" => "Create an account",
      "sign_in" => "Sign in"
    )
    shared = I18n.t("shared").deep_stringify_keys
    expect(shared).to include(
      "cancel" => "Cancel",
      "footer" => { "language" => "Language" }
    )
    expect(shared["navbar"]).to include(
      "account" => "Account",
      "api" => "API tokens",
      "sign_out" => "Sign out",
      "sign_in" => "Sign in",
      "sign_up" => "Sign up"
    )
    expect(I18n.t("pages.home.signed_in_as_html", email: "user@example.com"))
      .to eq("Signed in as user@example.com")
  end

  it "defines task and list copy used by the forms and filters" do
    expect(I18n.t("tasks").deep_stringify_keys).to include(
      "actions" => { "complete" => "Complete", "delete" => "Delete", "edit" => "Edit" },
      "form" => {
        "title" => "Title",
        "notes" => "Notes",
        "due_on" => "Due date",
        "priority" => "Priority",
        "tags" => "Tags (comma-separated)"
      },
      "priorities" => { "low" => "Low", "normal" => "Normal", "high" => "High" }
    )
    expect(I18n.t("lists.filter").deep_stringify_keys).to include(
      "search" => "Search",
      "search_placeholder" => "Search tasks",
      "tag" => "Tag",
      "any_tag" => "Any tag",
      "status" => "Status",
      "due" => "Due date",
      "apply" => "Apply filters",
      "clear" => "Clear filters",
      "statuses" => { "all" => "All", "open" => "Open", "done" => "Done" },
      "due_options" => {
        "any" => "Any date",
        "overdue" => "Overdue",
        "today" => "Today",
        "week" => "This week",
        "none" => "No due date"
      }
    )
    expect(I18n.t("tasks.task.mark_completed", title: "Buy groceries"))
      .to eq("Mark as complete: Buy groceries")
    expect(I18n.t("tasks.task.due", date: "December 8, 2026"))
      .to eq("Due December 8, 2026")
  end

  it "defines membership, unsubscribe, reminder, and API token messages" do
    expect(I18n.t("memberships").deep_stringify_keys).to include(
      "create" => { "shared" => "List shared successfully." },
      "update" => { "updated" => "Member role updated successfully." },
      "destroy" => {
        "left" => "You left %{list}.",
        "removed" => "Member removed successfully."
      }
    )
    expect(I18n.t("unsubscribes").deep_stringify_keys).to include(
      "show" => {
        "title" => "Unsubscribe from reminders",
        "explanation" => "Stop receiving reminder emails for %{email}?",
        "confirm" => "Unsubscribe"
      },
      "create" => { "done" => "You have been unsubscribed from reminder emails." },
      "invalid" => "This unsubscribe link is invalid or has expired."
    )
    expect(I18n.t("reminder_mailer.due_tomorrow").deep_stringify_keys).to include(
      "heading" => "Tasks due on %{date}",
      "why" => "You are receiving this email because reminders are enabled for your account.",
      "unsubscribe" => "Unsubscribe from reminders"
    )
    expect(I18n.t("reminder_mailer.due_tomorrow.subject", count: 1))
      .to eq("1 task due tomorrow")
    expect(I18n.t("reminder_mailer.due_tomorrow.subject", count: 2))
      .to eq("2 tasks due tomorrow")
    expect(I18n.t("api_tokens.index.intro_html", docs: "<code>/api/v1</code>"))
      .to eq("Create a personal access token to use the <code>/api/v1</code> API.")
    expect(I18n.t("api_tokens.pagination.page_of", page: 2, total: 4)).to eq("Page 2 of 4")
  end
end
