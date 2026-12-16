require "test_helper"

class SitemapsControllerTest < ActionDispatch::IntegrationTest
  test "the sitemap lists the planning page but not the thank-you page" do
    get sitemap_path
    assert_response :success
    assert_includes response.body, "<loc>#{plan_url}</loc>"
    assert_includes response.body, "<loc>#{region_url("vatican-tours")}</loc>"
    assert_not_includes response.body, "thank-you"
  end
end
