require "test_helper"

class UsefulLinkTest < ActiveSupport::TestCase
  test "takes a path on this site or a full http(s) address" do
    tour = tours(:ancient_rome)
    assert tour.useful_links.new(label: "Tivoli", url: " /tours/tivoli ").valid?
    assert tour.useful_links.new(label: "Vatican", url: "https://www.vatican.va").valid?
    assert_not tour.useful_links.new(label: "Bad", url: "javascript:alert(1)").valid?
    assert_not tour.useful_links.new(label: "Bad", url: "tours/tivoli").valid?
  end
end
