require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "yaml"

# T-016: the articles starting page and the seven category pages.
class ArticleIndexTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  START_PAGE = "articles.html"
  EXCERPT_WORDS = 30

  def test_index_pages_use_the_new_layout_without_stock_photos
    assert_equal 7, categories.size
    index_pages.each do |path, doc|
      assert doc.at('link[href="/assets/css/site.css"]'), path
      assert_empty doc.css("main img"), path
    end
  end

  def test_starting_page_shows_every_category_in_menu_order
    assert_equal categories, start_page.css("main h2").map { |heading| heading.text.strip }
  end

  def test_starting_page_shows_the_three_newest_articles_of_each_category
    each_section do |name, section|
      assert_equal newest(name).first(3).map(&:url), entries(section).map { |entry| link(entry) }, name
    end
  end

  def test_starting_page_links_to_the_full_list_with_its_size
    each_section do |name, section|
      full_list = section.css("a").find { |anchor| decode(anchor["href"]) == "/categories/#{name}" }

      assert_equal "Όλα τα άρθρα: #{name} (#{newest(name).size})", full_list&.text.to_s.split.join(" ")
    end
  end

  def test_category_pages_list_all_their_articles_newest_first
    categories.each do |name|
      page = index_pages.fetch(category_path(name))

      assert_equal name, text(page, "main h1")
      assert_equal newest(name).map(&:url), entries(page).map { |entry| link(entry) }, name
      assert_equal "/categories/#{name}", decode(page.at('nav a[aria-current="page"]')&.[]("href"))
    end
  end

  def test_every_entry_has_a_title_greek_date_and_excerpt
    by_url = posts.to_h { |post| [post.url, post] }
    index_pages.each_value do |page|
      entries(page).each do |entry|
        post = by_url.fetch(link(entry))

        assert_equal post.data["title"].split.join(" "), text(entry, "a"), post.url
        assert_equal greek_date(post), text(entry, "time"), post.url
        assert_equal excerpt(post), text(entry, ".excerpt"), post.url
      end
    end
  end

  def test_index_pages_fit_on_a_phone
    index_pages.each_key do |path|
      page = visit(URI::DEFAULT_PARSER.escape(path), viewport: PHONE)

      assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width], path
    end
  end

  private

  def categories
    menu = YAML.load_file(File.join(ROOT, "_data/menu.yml"))
    menu.find { |item| item["link"] == "/articles" }["items"].map { |item| item["title"] }
  end

  def index_pages
    @index_pages ||= [START_PAGE, *categories.map { |name| category_path(name) }].to_h { |path| [path, parse(site_file(path))] }
  end

  def start_page
    index_pages.fetch(START_PAGE)
  end

  def category_path(name)
    "categories/#{name}.html"
  end

  def each_section
    sections = start_page.css("main section")
    assert_equal categories.size, sections.size
    categories.zip(sections).each { |name, section| yield name, section }
  end

  def entries(node)
    node.css(".article-list > li").tap { |items| refute_empty items, "No articles listed" }
  end

  def link(entry)
    entry.at("a")["href"]
  end

  def newest(name)
    posts.select { |post| post.data["categories"].include?(name) }.sort.reverse
  end

  # The opening words of the article as published, with an ellipsis when it goes on.
  def excerpt(post)
    words = parse(site_file(built_path(post))).at("article .prose").text.split
    words.size > EXCERPT_WORDS ? "#{words.first(EXCERPT_WORDS).join(" ")}…" : words.join(" ")
  end
end
