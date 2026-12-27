require "test_helper"

class Api::V1::ConfigControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get api_v1_config_url
    assert_response :success
  end
end
