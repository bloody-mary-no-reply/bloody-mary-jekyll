require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"

# T-031: the medical disclaimer in the footer.
class DisclaimerTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  WORDING = "Τα άρθρα έχουν ενημερωτικό χαρακτήρα και δεν υποκαθιστούν την ιατρική συμβουλή."
  MINIMUM_TEXT_SIZE = 14

  def test_every_page_shows_the_disclaimer_once_in_its_footer
    content_pages.each do |path, page|
      assert_equal [WORDING], page.css("footer .disclaimer").map { |line| line.text.split.join(" ") }, path
    end
  end

  def test_disclaimer_comes_just_before_the_copyright
    content_pages.each do |path, page|
      assert_equal "disclaimer", page.at("footer .copyright").previous_element&.[]("class"), path
    end
  end

  def test_disclaimer_is_readable_on_a_phone
    page = visit(built_path(posts.last), viewport: PHONE)
    line = page.at_css("footer .disclaimer") || flunk("No disclaimer")

    assert visible?(line)
    assert_operator line.evaluate("parseFloat(getComputedStyle(this).fontSize)"), :>=, MINIMUM_TEXT_SIZE
    assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width]
  end
end
