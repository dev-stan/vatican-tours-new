require "test_helper"

class NewsletterIssueTest < ActiveSupport::TestCase
  test "the current issue is the newest published one" do
    assert_equal newsletter_issues(:january), NewsletterIssue.current
    newsletter_issues(:draft_issue).published!
    assert_equal newsletter_issues(:draft_issue), NewsletterIssue.current
  end

  test "its edition names the month and number" do
    assert_equal "January 2027 · Issue #1", newsletter_issues(:january).edition
  end

  test "the month is stored as its first day, and numbers are unique" do
    issue = NewsletterIssue.create!(number: 3, month: Date.new(2027, 3, 17))
    assert_equal Date.new(2027, 3, 1), issue.month
    assert_not NewsletterIssue.new(number: 3, month: Date.current).valid?
  end

  test "live stories leave out posts that aren't live, in order" do
    assert_equal [ newsletter_issue_stories(:featured), newsletter_issue_stories(:untitled) ], newsletter_issues(:january).live_stories
  end
end
