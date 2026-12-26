require_relative "test_helper"
require "uri"
require "yaml"

# T-010: the new default layout, living beside Porto until every page has moved to it.
class LayoutTest < Minitest::Test
  include SiteHelper

  PORTO_STYLESHEET = "/assets/css/theme.css"
  SITE_STYLESHEET = "/assets/css/site.css"

  # The 404 page is the first to move; T-015 to T-020 move the rest.
  def test_error_page_uses_the_new_layout
    assert_includes new_pages.keys, "404.html"
  end

  def test_every_page_uses_exactly_one_design
    offenders = content_pages.reject { |_, doc| (stylesheets(doc) & [PORTO_STYLESHEET, SITE_STYLESHEET]).one? }

    assert_empty offenders.keys
  end

  def test_new_pages_load_one_stylesheet_and_nothing_from_porto
    each_new_page do |path, doc|
      assert_equal [SITE_STYLESHEET], stylesheets(doc), path
      assert_empty doc.css('script[src*="/assets/vendor/"], script[src*="/assets/js/theme"]'), path
    end
  end

  def test_new_pages_have_semantic_landmarks
    each_new_page do |path, doc|
      ["body > header", "body > header nav", "body > main", "main h1", "body > footer"].each do |landmark|
        assert_equal 1, doc.css(landmark).size, "#{landmark} in #{path}"
      end
    end
  end

  def test_navigation_reaches_every_page_in_the_menu
    each_new_page do |path, doc|
      links = doc.css("header nav a").map { |link| URI.decode_www_form_component(link["href"].to_s) }

      assert_empty menu_links - links, "Missing from the menu in #{path}"
      refute_includes links, "#", "Dead menu link in #{path}"
    end
  end

  def test_footer_offers_the_contact_email
    each_new_page do |path, doc|
      assert doc.at(%(footer a[href="mailto:#{config["email"]}"])), path
    end
  end

  def test_stylesheet_is_built_from_our_own_sass
    refute_empty site_file("assets/css/site.css").strip
    assert_empty Dir.glob("**/*.scss", base: SITE)
    refute File.exist?(File.join(SITE, "assets/main.css")), "Minima's stylesheet is still published"
    assert_empty config.keys & %w[theme sass], "Minima settings remain in _config.yml"
  end

  private

  def new_pages
    @new_pages ||= content_pages.select { |_, doc| stylesheets(doc).include?(SITE_STYLESHEET) }
  end

  def each_new_page(&block)
    refute_empty new_pages, "No page uses the new layout"
    new_pages.each(&block)
  end

  def stylesheets(doc)
    doc.css('link[rel="stylesheet"]').map { |link| link["href"] }
  end

  def menu_links
    menu = YAML.load_file(File.join(ROOT, "_data/menu.yml"))
    menu.flat_map { |item| [item, *item["items"]] }.filter_map { |item| item["link"] }
  end

  def config
    @config ||= YAML.load_file(File.join(ROOT, "_config.yml"))
  end
end
