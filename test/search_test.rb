require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "json"
require "zlib"

# T-027: the search box on the articles page.
class SearchTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  PAGE = "articles.html"
  INDEX = "search.json"
  MAXIMUM_DOWNLOAD = 120_000 # bytes, compressed as GitHub Pages sends it
  MINIMUM_TAP_HEIGHT = 44
  SIZE_THAT_STOPS_PHONES_ZOOMING = 16

  def test_index_lists_every_article_newest_first_and_stays_small
    expected = posts.sort.reverse.map { |post| [post.data["title"].split.join(" "), post.url, post.data["categories"], greek_date(post), listed_excerpts.fetch(post.url), full_text(post)] }

    assert_equal expected, index.map { |entry| entry.values_at("title", "url", "categories", "date", "excerpt", "text") }
    assert_operator Zlib.gzip(site_file(INDEX)).bytesize, :<=, MAXIMUM_DOWNLOAD
  end

  def test_search_ignores_accents_and_capitals
    ["θρομβωση", "ΘΡΌΜΒΩΣΗ", "sintrom", "αιματοκριτησ"].each do |query|
      refute_empty matching(query), query
      assert_search_finds matching(query), query
    end
  end

  def test_every_word_has_to_match_in_any_order
    refute_empty matching("κύηση ηπαρίνη")
    assert_equal matching("κύηση ηπαρίνη"), matching("ηπαρίνη κύηση")
    assert_search_finds matching("κύηση ηπαρίνη"), "ηπαρίνη κύηση"
  end

  def test_articles_with_the_words_in_their_title_come_first
    in_title, in_text = matching("ασπιρίνη").partition { |url| plain(title_of(url)).include?("ασπιρινη") }

    refute_empty in_title
    refute_empty in_text
    assert_search_finds in_title + in_text, "ασπιρίνη"
  end

  def test_results_replace_the_categories_until_the_box_is_cleared
    page = search_for("ξξξ")
    assert_eventually("Δεν βρέθηκαν άρθρα") { status(page) }
    refute visible?(page.at_css(".category-grid"))

    page.at_css("main input").focus.type(*[:Backspace] * 3)
    assert_eventually(true) { visible?(page.at_css(".category-grid")) }
    assert_empty status(page)
  end

  def test_index_is_only_downloaded_when_someone_searches
    page = visit(PAGE, viewport: DESKTOP)
    refute_includes downloads(page), INDEX

    box(page).focus.type("θρόμβωση")
    assert_eventually(1) { downloads(page).count(INDEX) }
  end

  def test_visitors_are_told_when_the_search_does_not_work
    page = visit(PAGE, viewport: DESKTOP)
    page.network.blocklist = [/#{Regexp.escape(INDEX)}/]
    box(page).focus.type("θρόμβωση")

    assert_eventually("Η αναζήτηση δεν είναι διαθέσιμη αυτή τη στιγμή") { status(page) }
    assert visible?(page.at_css(".category-grid"))
  end

  def test_box_is_labelled_easy_to_use_on_a_phone_and_absent_without_javascript
    page = visit(PAGE, viewport: PHONE)

    assert_equal "Αναζήτηση άρθρων", box(page).evaluate("this.labels[0].textContent.trim()")
    assert_operator box(page).evaluate("this.offsetHeight"), :>=, MINIMUM_TAP_HEIGHT
    assert_operator box(page).evaluate("parseFloat(getComputedStyle(this).fontSize)"), :>=, SIZE_THAT_STOPS_PHONES_ZOOMING
    assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width]
    refute visible?(box(visit(PAGE, viewport: PHONE, javascript: false)))
  end

  private

  def index
    @index ||= JSON.parse(site_file(INDEX))
  end

  def listed_excerpts
    @listed_excerpts ||= content_pages.select { |path, _| path.start_with?("categories/") }.values
      .flat_map { |page| page.css(".article-list > li").map { |entry| [entry.at("a")["href"], text(entry, ".excerpt")] } }.to_h
  end

  def matching(query)
    found = index.select { |entry| all_words?(query, entry.values_at("title", "categories", "text").join(" ")) }
    found.partition { |entry| all_words?(query, entry["title"]) }.flatten.map { |entry| entry["url"] }
  end

  def all_words?(query, text)
    plain(query).split.all? { |word| plain(text).include?(word) }
  end

  def title_of(url)
    index.find { |entry| entry["url"] == url }["title"]
  end

  def full_text(post)
    text(content_pages.fetch(built_path(post)), "article .prose")
  end

  def plain(text)
    text.unicode_normalize(:nfd).gsub(/\p{M}/, "").downcase.tr("ς", "σ")
  end

  def assert_search_finds(expected, query)
    page = search_for(query)

    assert_eventually(expected, query) { page.evaluate("[...document.querySelectorAll('.search .article-list a')].map((link) => link.getAttribute('href'))") }
    assert_equal expected.size == 1 ? "1 άρθρο" : "#{expected.size} άρθρα", status(page)
  end

  def search_for(query)
    visit(PAGE, viewport: DESKTOP).tap { |page| box(page).focus.type(query) }
  end

  def box(page)
    page.at_css("main input[type=search]") || flunk("No search box")
  end

  def status(page)
    page.at_css(".search [role=status]").text.strip
  end

  def downloads(page)
    page.network.traffic.map { |exchange| File.basename(exchange.url.to_s) }
  end

  # Results arrive a moment after typing: waits up to three seconds for the expected value.
  def assert_eventually(expected, message = nil)
    deadline = Time.now + 3
    sleep 0.05 until (actual = yield) == expected || Time.now > deadline
    assert_equal expected, actual, message
  end
end
