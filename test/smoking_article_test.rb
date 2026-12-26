require_relative "test_helper"
require_relative "articles_helper"
require "json"

# T-028: a slip in its file name had published this article at an address ending in /html.html.
class SmokingArticleTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  FOLDER = "εγκυμοσύνη/2015/11/22/"
  ADDRESS = "#{FOLDER}Κάπνισμα-στην-εγκυμοσύνη.-Κίνδυνοι-για-το-έμβρυο-και-το-νεογνό.html"
  OLD_ADDRESS = ADDRESS.sub(/\.html\z/, "/html.html")
  CORRECTED = ["Το κάπνισμα στην εγκυμοσύνη είναι", "εμφάνιση επιπλοκών της κύησης", "αυξάνει τον κίνδυνο για", "άγνωστης αιτιολογίας", "ζητήστε άμεσα βοήθεια"].freeze

  def test_article_has_a_proper_address
    article = content_pages[ADDRESS] || flunk("No article at #{ADDRESS}")

    assert_equal "Κάπνισμα στην εγκυμοσύνη. Κίνδυνοι για το έμβρυο και το νεογνό.", text(article, "article h1")
    assert_equal "22 Νοεμβρίου 2015", text(article, "article time")
  end

  def test_old_address_redirects_to_the_new_one
    target = parse(site_file(OLD_ADDRESS)).at('meta[http-equiv="refresh"]')&.[]("content")

    assert_equal "0; url=https://haematologist.gr/#{ADDRESS}", decode(target)
  end

  def test_lists_search_and_sitemap_use_the_new_address
    category = content_pages.fetch("categories/Εγκυμοσύνη.html").css(".article-list a").map { |link| link["href"] }
    search = JSON.parse(site_file("search.json")).map { |entry| entry["url"] }
    sitemap = parse(site_file("sitemap.xml")).css("loc").map { |address| address.text.delete_prefix("https://haematologist.gr") }

    [category, search, sitemap].each do |addresses|
      assert_includes addresses.map { |address| decode(address) }, "/#{ADDRESS}"
      refute_includes addresses.map { |address| decode(address) }, "/#{OLD_ADDRESS}"
    end
  end

  def test_no_article_file_name_has_the_same_slip
    assert_empty Dir.glob("_posts/*", base: ROOT).grep_v(/[^.]\.md\z/)
    assert_empty posts.map { |post| built_path(post) }.grep(%r{/html\.html\z})
  end

  def test_spelling_is_corrected
    words = posts.find { |post| post.data["title"].start_with?("Κάπνισμα στην εγκυμοσύνη") }.then { |post| text(content_pages.fetch(built_path(post)), "article .prose") }

    CORRECTED.each { |passage| assert_includes words, passage }
  end
end
