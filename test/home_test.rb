require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "yaml"

# T-015: the homepage, the last page to leave Porto.
class HomeTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  PAGE = "index.html"
  TEXTS = YAML.load_file(File.join(__dir__, "fixtures/home_texts.yml")).freeze
  COUNTED = {
    "Δημοσιεύσεις" => ["/publications", %w[international_publications greek_publications]],
    "Ανακοινώσεις" => ["/announcements", %w[international_announcements greek_announcements]],
    "Παρουσιάσεις" => ["/presentations", %w[talks reviews bibliographies case_reports]]
  }.freeze

  def test_no_page_uses_porto_any_more
    porto = content_pages.select { |_, doc| doc.at('link[href*="/assets/css/theme"], link[href*="/assets/vendor/"], script[src*="/assets/vendor/"]') }

    assert_empty porto.keys
    assert_equal "/", home.at('nav a[aria-current="page"]')&.[]("href")
  end

  def test_opening_shows_who_she_is_and_where_to_go_next
    opening = home.at("main .hero") || flunk("No opening section")

    assert_equal "Θεώνη Κανελλοπούλου", text(opening, "h1")
    assert_includes opening.text, "Επιμελήτρια Α', Ωνάσειο Νοσοκομείο"
    assert_equal "Θεώνη Κανελλοπούλου", opening.at("img")&.[]("alt")
    assert_equal({ "Βιογραφικό" => "/cv", "Άρθρα" => "/articles" }, opening.css("a.button").to_h { |link| [link.text.strip, link["href"]] })
  end

  def test_welcome_stays_and_the_text_about_haematology_moves
    welcome = words(home.at("main"))
    haematology = words(parse(site_file("haematology.html")).at("main"))

    TEXTS["welcome"].each { |passage| assert_includes welcome, passage }
    TEXTS["haematology"].each do |passage|
      assert_includes haematology, passage
      refute_includes welcome, passage
    end
  end

  def test_topics_link_to_every_category_in_menu_order
    menu = YAML.load_file(File.join(ROOT, "_data/menu.yml")).find { |item| item["link"] == "/articles" }["items"]

    assert_equal menu.map { |item| [item["title"], item["link"]] }, home.css("main .expertise a").map { |link| [link.text.strip, decode(link["href"])] }
  end

  def test_latest_articles_are_the_three_newest
    newest = posts.sort.reverse.first(3).map { |post| [post.data["title"].split.join(" "), post.url, greek_date(post)] }

    assert_equal newest, home.css("main .article-list > li").map { |entry| [text(entry, "a"), entry.at("a")["href"], text(entry, "time")] }
  end

  def test_numbers_match_the_data_and_link_to_their_pages
    expected = COUNTED.map { |label, (link, files)| [files.sum { |file| YAML.load_file(File.join(ROOT, "_data/#{file}.yml")).size }.to_s, label, link] }
    expected << [posts.size.to_s, "Άρθρα", "/articles"]

    assert_equal expected, home.css("main .numbers a").map { |link| [text(link, "strong"), text(link, "span"), link["href"]] }
  end

  def test_photo_is_not_stretched_and_the_page_fits_on_a_phone
    [PHONE, DESKTOP].each do |viewport|
      page = visit(PAGE, viewport: viewport)
      photo = page.at_css("main .hero img") || flunk("No photo")
      shown, actual = photo.evaluate("[this.offsetWidth, this.naturalWidth]")

      assert_operator shown, :>, 100
      assert_operator shown, :<=, actual
      assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, viewport[:width]
    end
  end

  private

  def home
    @home ||= parse(site_file(PAGE))
  end

  def words(node)
    node&.text.to_s.split.join(" ")
  end
end
