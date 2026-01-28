require "test_helper"

class TaskTest < ActiveSupport::TestCase
  # Validation tests
  test "should be valid with valid attributes" do
    task = Task.new(title: "Valid Task", description: "A valid description")
    assert task.valid?
  end

  test "should require title" do
    task = Task.new(description: "No title")
    assert_not task.valid?
    assert_includes task.errors[:title], "can't be blank"
  end

  test "should enforce title maximum length" do
    task = Task.new(title: "a" * 256)
    assert_not task.valid?
    assert_includes task.errors[:title], "is too long (maximum is 255 characters)"
  end

  test "should enforce description maximum length" do
    task = Task.new(title: "Valid", description: "a" * 5001)
    assert_not task.valid?
    assert_includes task.errors[:description], "is too long (maximum is 5000 characters)"
  end

  test "should allow blank description" do
    task = Task.new(title: "No description")
    assert task.valid?
  end

  test "should default completed to false" do
    task = Task.create!(title: "New task")
    assert_equal false, task.completed
  end

  # Scope tests
  test "completed scope returns only completed tasks" do
    completed_tasks = Task.completed
    completed_tasks.each do |task|
      assert task.completed?
    end
  end

  test "pending scope returns only pending tasks" do
    pending_tasks = Task.pending
    pending_tasks.each do |task|
      assert_not task.completed?
    end
  end

  test "recent scope returns tasks in descending order" do
    tasks = Task.recent
    return if tasks.size < 2

    tasks.each_cons(2) do |newer, older|
      assert newer.created_at >= older.created_at
    end
  end

  # Instance method tests
  test "complete! marks task as completed" do
    task = tasks(:pending_task)
    task.complete!
    assert task.completed?
  end

  test "pending! marks task as pending" do
    task = tasks(:completed_task)
    task.pending!
    assert_not task.completed?
  end

  test "status returns completed for completed tasks" do
    task = tasks(:completed_task)
    assert_equal "completed", task.status
  end

  test "status returns pending for pending tasks" do
    task = tasks(:pending_task)
    assert_equal "pending", task.status
  end
end
