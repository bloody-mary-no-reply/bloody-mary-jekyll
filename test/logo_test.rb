require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"

# T-035: the logo, a red blood cell drawn as an SVG, and the browser-tab icon made from it.
class LogoTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  LOGO = "assets/img/logo.svg"
  ICON = "assets/img/favicon.ico"
  MAXIMUM_SIZE = 2_000
  MINIMUM_TAP_SIZE = 44

  def test_every_page_shows_the_logo_as_a_link_to_the_homepage
    content_pages.each do |path, page|
      link = page.at("header a.site-logo")

      assert_equal "/", link["href"], path
      assert_equal ["/#{LOGO}", "Θεώνη Κανελλοπούλου - Αιματολόγος"], %w[src alt].map { |name| link.at("img")[name] }, path
    end
  end

  def test_logo_is_a_small_drawing_in_the_colours_of_the_site
    drawing = File.read(File.join(ROOT, LOGO))
    colours = File.read(File.join(ROOT, "_sass/_colours.scss")).scan(/--(?:accent|accent-strong|on-accent): (#\h+)/).flatten

    assert_operator drawing.bytesize, :<=, MAXIMUM_SIZE
    assert_match(/viewBox="0 0 48 48"/, drawing)
    refute_match(/<image|<text|base64/, drawing)
    assert_empty drawing.scan(/#\h{3,6}/).uniq - colours
  end

  def test_browser_tab_uses_the_logo_with_an_icon_for_older_browsers
    content_pages.each do |path, page|
      assert_equal ["/#{ICON}", "/#{LOGO}"], page.css('link[rel="icon"]').map { |link| link["href"] }, path
    end
    assert_equal [16, 32, 48], icon_sizes
  end

  def test_icon_for_older_browsers_shows_the_same_red_blood_cell
    centres = [ICON, LOGO].map { |path| colour_at_the_centre(path) }

    assert_equal [[143, 21, 21, 255]] * 2, centres
  end

  def test_logo_loads_and_is_easy_to_tap
    [PHONE, DESKTOP].each do |viewport|
      page = visit("index.html", viewport: viewport)
      link = page.at_css("header a.site-logo")

      assert link.at_css("img").evaluate("this.complete && this.naturalWidth > 0")
      assert_operator link.evaluate("Math.min(this.offsetWidth, this.offsetHeight)"), :>=, MINIMUM_TAP_SIZE
      assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, viewport[:width]
    end
  end

  def test_old_logo_is_gone
    refute_path_exists File.join(ROOT, "assets/img/logo2.jpg")
    assert_empty pages_matching(/logo2\.jpg/)
  end

  private

  def colour_at_the_centre(path)
    page = visit("index.html", viewport: DESKTOP)
    page.execute("window.picture = new Image(); picture.src = '/#{path}'")
    sleep 0.05 until page.evaluate("picture.complete")
    page.evaluate(<<~JS)
      (() => {
        const canvas = Object.assign(document.createElement("canvas"), { width: 48, height: 48 }).getContext("2d");
        canvas.drawImage(picture, 0, 0, 48, 48);
        return [...canvas.getImageData(24, 24, 1, 1).data];
      })()
    JS
  end

  # An ICO file starts with a count of images, then 16 bytes for each, beginning with its width.
  def icon_sizes
    icon = File.binread(File.join(ROOT, ICON))
    count = icon[4, 2].unpack1("v")
    Array.new(count) { |index| icon.getbyte(6 + 16 * index) }
  end
end
