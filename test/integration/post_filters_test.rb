require "test_helper"

class PostFiltersTest < ActionDispatch::IntegrationTest
  test "category totals include only visible posts and retain empty categories" do
    posts(:draft_post).update!(category: categories(:tech))
    post session_path, params: { email: users(:bob).email, password: "password123" }
    get categories_path
    assert_select "li", text: /Technology\s+\(1\)/
    assert_select "li", text: /Lifestyle\s+\(0\)/

    post session_path, params: { email: users(:alice).email, password: "password123" }
    get categories_path
    assert_select "li", text: /Technology\s+\(2\)/
  end

  test "search matches literal wildcards and ignores case in content" do
    posts(:published_post).update!(content: "Save 50%_OFF!")
    posts(:bobs_post).update!(content: "Save 500XOFF!")
    get posts_path, params: { q: "50%_off!" }
    assert_response :success
    assert_select "h2 a", count: 1
    assert_select "h2 a", count: 1, text: posts(:published_post).title
  end

  test "category and title filters persist together and exclude private drafts" do
    tech = categories(:tech)
    posts(:draft_post).update!(category: tech)
    get posts_path, params: { q: "POST", category_id: tech.id }
    assert_response :success
    assert_select "h2 a", count: 1
    assert_select "h2 a", count: 1, text: posts(:published_post).title
    assert_select "input[name=category_id][value=?]", tech.id.to_s
    assert_select "a[href=?]", posts_path(q: "POST"), text: "All"
    assert_select "a[href=?]", posts_path(category_id: categories(:life).id, q: "POST")
  end
end
