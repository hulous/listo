require "rails_helper"

RSpec.describe Task, type: :model do
  subject(:task) { build(:task) }

  describe "database" do
    it { is_expected.to have_db_column(:list_id).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:title).of_type(:string).with_options(null: false) }
    it { is_expected.to have_db_column(:notes).of_type(:text) }
    it { is_expected.to have_db_column(:due_on).of_type(:date) }
    it { is_expected.to have_db_column(:priority).of_type(:integer).with_options(null: false, default: "normal") }
    it { is_expected.to have_db_column(:completed).of_type(:boolean).with_options(null: false, default: false) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:list).touch(true) }
  end

  describe "normalization" do
    it "squishes whitespace from the title" do
      task.title = "  Buy   groceries  "

      expect(task.title).to eq("Buy groceries")
    end

    it "strips notes and converts blank notes to nil" do
      task.notes = "  Remember this  "
      expect(task.notes).to eq("Remember this")

      task.notes = "   "
      expect(task.notes).to be_nil
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_length_of(:title).is_at_most(200) }
    it { is_expected.to validate_length_of(:notes).is_at_most(5_000) }

    it "is valid with a title and list" do
      expect(task).to be_valid
    end
  end

  describe "priority" do
    it "defaults to normal" do
      expect(described_class.new.priority).to eq("normal")
    end

    it "supports low, normal, and high priorities" do
      expect(described_class.priorities).to eq("low" => 0, "normal" => 1, "high" => 2)
    end

    it "rejects unknown priorities" do
      task.priority = :urgent

      expect(task).not_to be_valid
    end
  end

  describe "completion" do
    it "sets completed_at when completed" do
      task.completed = true

      task.save!

      expect(task.completed_at).to be_present
    end

    it "clears completed_at when reopened" do
      task.save!
      task.update!(completed: true)
      task.update!(completed: false)

      expect(task.completed_at).to be_nil
    end

    it "toggles completion" do
      task.save!

      expect { task.toggle_completion! }.to change(task, :completed).from(false).to(true)
      expect { task.toggle_completion! }.to change(task, :completed).from(true).to(false)
    end
  end

  describe "scopes" do
    let!(:incomplete_task) { create(:task, completed: false) }
    let!(:completed_task) { create(:task, completed: true) }

    it "returns incomplete and done tasks" do
      tasks = described_class.where(id: [ incomplete_task.id, completed_task.id ])

      expect(tasks.incomplete).to contain_exactly(incomplete_task)
      expect(tasks.done).to contain_exactly(completed_task)
    end

    it "orders incomplete tasks before completed tasks and high priority first" do
      low = create(:task, priority: :low, due_on: Date.current + 2.days)
      high = create(:task, priority: :high, due_on: Date.current + 3.days)

      expect(described_class.where(id: [ high, low ]).ordered).to eq([ high, low ])
    end
  end

  describe "#overdue?" do
    it "is true for an incomplete task past its due date" do
      task.due_on = Date.current - 1.day

      expect(task).to be_overdue
    end

    it "is false when completed, not due, or due today" do
      expect(build(:task, completed: true, due_on: Date.current - 1.day)).not_to be_overdue
      expect(build(:task, due_on: nil)).not_to be_overdue
      expect(build(:task, due_on: Date.current)).not_to be_overdue
    end
  end

  describe "tags" do
    it "normalizes and deduplicates tag names" do
      task.tag_list = " Errands, HOME, errands "

      expect(task.tag_list).to eq("errands, home")
    end

    it "saves tags and replaces existing tags" do
      task.save!
      task.update!(tag_list: " Errands, Home ")

      expect(task.reload.tags.pluck(:name)).to contain_exactly("errands", "home")

      task.update!(tag_list: "work")

      expect(task.reload.tags.pluck(:name)).to eq([ "work" ])
    end

    it "rejects more than ten tags" do
      task.tag_list = (1..11).map { |index| "tag#{index}" }.join(",")

      expect(task).not_to be_valid
      expect(task.errors[:tag_list]).to be_present
    end

    it "rejects tags longer than thirty characters" do
      task.tag_list = "a" * 31

      expect(task).not_to be_valid
      expect(task.errors[:tag_list]).to be_present
    end
  end

  describe "#move_by!" do
    it "moves a task by the requested offset" do
      first = create(:task, list: task.list, position: 1)
      second = create(:task, list: task.list, position: 2)
      third = create(:task, list: task.list, position: 3)

      second.move_by!(1)

      expect(task.list.tasks.ordered).to eq([ first, third, second ])
    end

    it "raises when the task is not in its list's task order" do
      task.save!
      allow(task.list.tasks).to receive(:ordered).and_return(double(ids: []))

      expect { task.move_by!(1) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
