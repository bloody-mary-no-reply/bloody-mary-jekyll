require_relative "test_helper"
require_relative "articles_helper"

# T-038: the homepage has its own list of articles, so its footer has none.
class FooterTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  HOMEPAGE = "index.html"
  HEADING = "Πρόσφατα άρθρα"

  def test_homepage_shows_the_recent_articles_once
    home = parse(site_file(HOMEPAGE))

    assert_equal 1, home.css("h2").count { |heading| heading.text.strip == HEADING }
    assert_empty home.css("footer li")
  end

  def test_homepage_footer_keeps_the_contact_details_and_copyright
    footer = parse(site_file(HOMEPAGE)).at("footer")

    assert_equal "Επικοινωνία", text(footer, "h2")
    assert_includes text(footer, ".copyright"), "Θεώνη Κανελλοπούλου"
  end

  def test_every_other_page_keeps_the_four_newest_articles
    newest = posts.sort.reverse.first(4).map(&:url)
    others = content_pages.reject { |path, _| path.to_s.delete_prefix("/") == HOMEPAGE }

    assert_equal content_pages.size - 1, others.size
    others.each { |path, doc| assert_equal newest, doc.css("footer li a").map { |link| link["href"] }, path }
  end
end
