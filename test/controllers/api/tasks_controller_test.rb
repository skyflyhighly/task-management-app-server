require "test_helper"

class Api::TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @task = tasks(:pending_task)
    @completed_task = tasks(:completed_task)
  end

  # INDEX tests
  test "should get index" do
    get api_tasks_url
    assert_response :success

    json_response = JSON.parse(response.body)
    assert json_response.key?("data")
    assert json_response.key?("meta")
    assert_equal "all", json_response["meta"]["status_filter"]
  end

  test "should filter completed tasks" do
    get api_tasks_url, params: { status: "completed" }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal "completed", json_response["meta"]["status_filter"]
    json_response["data"].each do |task|
      assert_equal true, task["completed"]
    end
  end

  test "should filter pending tasks" do
    get api_tasks_url, params: { status: "pending" }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal "pending", json_response["meta"]["status_filter"]
    json_response["data"].each do |task|
      assert_equal false, task["completed"]
    end
  end

  test "should search tasks by title" do
    get api_tasks_url, params: { search: "groceries" }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert json_response["data"].any? { |task| task["title"].downcase.include?("groceries") }
  end

  test "should search tasks by description" do
    get api_tasks_url, params: { search: "vegetables" }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert json_response["data"].any? { |task| task["description"]&.downcase&.include?("vegetables") }
  end

  test "should combine search with status filter" do
    get api_tasks_url, params: { status: "pending", search: "groceries" }
    assert_response :success

    json_response = JSON.parse(response.body)
    json_response["data"].each do |task|
      assert_equal false, task["completed"]
    end
  end

  test "should return empty results for non-matching search" do
    get api_tasks_url, params: { search: "nonexistentterm12345" }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal 0, json_response["data"].size
  end

  # SHOW tests
  test "should show task" do
    get api_task_url(@task)
    assert_response :success

    json_response = JSON.parse(response.body)
    assert json_response.key?("data")
    assert_equal @task.id, json_response["data"]["id"]
  end

  test "should return 404 for non-existent task" do
    get api_task_url(id: 999999)
    assert_response :not_found

    json_response = JSON.parse(response.body)
    assert_equal "Not Found", json_response["error"]
  end

  # CREATE tests
  test "should create task" do
    assert_difference("Task.count") do
      post api_tasks_url, params: { task: { title: "New Task", description: "Test description" } }
    end
    assert_response :created

    json_response = JSON.parse(response.body)
    assert_equal "New Task", json_response["data"]["title"]
    assert_equal false, json_response["data"]["completed"]
  end

  test "should create completed task" do
    post api_tasks_url, params: { task: { title: "Completed Task", completed: true } }
    assert_response :created

    json_response = JSON.parse(response.body)
    assert_equal true, json_response["data"]["completed"]
  end

  test "should not create task without title" do
    assert_no_difference("Task.count") do
      post api_tasks_url, params: { task: { description: "No title" } }
    end
    assert_response :unprocessable_entity

    json_response = JSON.parse(response.body)
    assert json_response.key?("error")
    assert_includes json_response["message"], "Title can't be blank"
  end

  test "should not create task with title too long" do
    assert_no_difference("Task.count") do
      post api_tasks_url, params: { task: { title: "a" * 256 } }
    end
    assert_response :unprocessable_entity
  end

  # UPDATE tests
  test "should update task" do
    patch api_task_url(@task), params: { task: { title: "Updated Title" } }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal "Updated Title", json_response["data"]["title"]
  end

  test "should mark task as completed" do
    patch api_task_url(@task), params: { task: { completed: true } }
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal true, json_response["data"]["completed"]
  end

  test "should not update task with invalid data" do
    patch api_task_url(@task), params: { task: { title: "" } }
    assert_response :unprocessable_entity
  end

  test "should return 404 when updating non-existent task" do
    patch api_task_url(id: 999999), params: { task: { title: "Test" } }
    assert_response :not_found
  end

  # DESTROY tests
  test "should destroy task" do
    assert_difference("Task.count", -1) do
      delete api_task_url(@task)
    end
    assert_response :no_content
  end

  test "should return 404 when deleting non-existent task" do
    delete api_task_url(id: 999999)
    assert_response :not_found
  end
end
