require "test_helper"

class Api::HealthControllerTest < ActionDispatch::IntegrationTest
  test "should return health status" do
    get api_health_url
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal "ok", json_response["status"]
    assert json_response.key?("timestamp")
    assert json_response.key?("version")
  end
end
