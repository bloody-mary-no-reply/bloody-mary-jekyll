require_relative "test_helper"
require_relative "browser_helper"
require "jekyll"
require "uri"
require "yaml"

# T-011: the menu on phones and desktops, driven in a real browser.
class NavigationTest < Minitest::Test
  include SiteHelper
  include BrowserHelper

  PAGE = "404.html"

  def test_current_page_is_marked_in_the_menu
    { "/" => "/", "/cv.html" => "/cv", "/categories/Αντιπηκτική Αγωγή.html" => "/categories/Αντιπηκτική Αγωγή" }.each do |url, link|
      assert_equal [link], current_links(url), url
    end
    assert_empty current_links("/404.html")
  end

  def test_phone_menu_opens_and_closes_with_its_button
    page = visit(PAGE, viewport: PHONE)
    refute visible?(menu(page))

    menu_button(page).click
    assert visible?(menu(page))
    assert_equal "true", expanded(menu_button(page))

    menu_button(page).click
    refute visible?(menu(page))
    assert_equal "false", expanded(menu_button(page))
  end

  def test_phone_page_never_scrolls_sideways
    page = visit(PAGE, viewport: PHONE)
    assert_operator page_width(page), :<=, PHONE[:width], "menu closed"

    menu_button(page).click
    submenu_buttons(page).each do |button|
      button.click
      assert_operator page_width(page), :<=, PHONE[:width], "submenu open"
    end
  end

  def test_desktop_shows_the_menu_and_opens_one_submenu_at_a_time
    page = visit(PAGE, viewport: DESKTOP)
    assert visible?(menu(page))
    refute visible?(menu_button(page))
    assert_empty open_submenus(page)

    submenu_buttons(page).each do |button|
      button.click
      assert_equal 1, open_submenus(page).size
      assert_equal "true", expanded(button)
    end
  end

  def test_escape_closes_the_submenu_and_returns_focus_to_its_button
    page = visit(PAGE, viewport: DESKTOP)
    button = submenu_buttons(page).first
    button.click
    page.keyboard.type(:Tab, :Escape)

    assert_empty open_submenus(page)
    assert button.evaluate("this === document.activeElement"), "focus was lost"
  end

  def test_clicking_elsewhere_closes_the_submenu
    page = visit(PAGE, viewport: DESKTOP)
    submenu_buttons(page).first.click
    page.at_css("footer h2").click

    assert_empty open_submenus(page)
  end

  def test_without_javascript_the_whole_menu_is_visible_and_has_no_dead_buttons
    page = visit(PAGE, viewport: PHONE, javascript: false)
    links = page.css("header nav a")

    refute_empty links
    assert links.all? { |link| visible?(link) }
    assert_empty page.css("header button").select { |button| visible?(button) }
  end

  private

  def menu(page)
    page.at_css("#site-menu") || flunk("No #site-menu")
  end

  def menu_button(page)
    page.at_css('header button[aria-controls="site-menu"]') || flunk("No menu button")
  end

  def submenu_buttons(page)
    page.css("#site-menu button[aria-expanded]").tap { |buttons| refute_empty buttons, "No submenu buttons" }
  end

  def open_submenus(page)
    page.css("#site-menu ul").select { |submenu| visible?(submenu) }
  end

  def expanded(button)
    button.attribute("aria-expanded")
  end

  def page_width(page)
    page.evaluate("document.documentElement.scrollWidth")
  end

  def current_links(url)
    Nokogiri::HTML(render_header(url)).css('nav a[aria-current="page"]').map { |link| URI.decode_www_form_component(link["href"]) }
  end

  def render_header(url)
    site = Jekyll::Site.new(Jekyll.configuration("source" => ROOT, "quiet" => true))
    payload = { "page" => { "url" => url }, "site" => { "data" => { "menu" => YAML.load_file(File.join(ROOT, "_data/menu.yml")) } } }
    Liquid::Template.parse("{% include site-header.html %}").render!(payload, registers: { site: site, page: payload["page"] })
  end
end
