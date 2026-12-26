require_relative "test_helper"
require_relative "browser_helper"
require_relative "contrast_helper"
require_relative "articles_helper"

# T-014: a warm dark palette for visitors whose device is set to dark.
class DarkModeTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ContrastHelper
  include ArticlesHelper

  LIGHT = { "background" => "rgb(255, 255, 255)", "text" => "rgb(36, 32, 31)", "link" => "rgb(185, 28, 28)", "button" => "rgb(185, 28, 28)" }.freeze
  DARK = { "background" => "rgb(28, 24, 23)", "text" => "rgb(236, 230, 227)", "link" => "rgb(242, 139, 130)", "button" => "rgb(242, 139, 130)" }.freeze
  PAGES = %w[index.html cv.html haematology.html articles.html publications.html contact.html 404.html].freeze

  def test_page_follows_the_setting_of_the_device
    assert_equal DARK, colours(visit_in("dark", "index.html"))
    assert_equal LIGHT, colours(visit_in("light", "index.html"))
  end

  def test_every_colour_has_a_dark_version
    light, dark = File.read(File.join(ROOT, "_sass/_colours.scss")).split("prefers-color-scheme: dark").map { |part| part.scan(/(--[\w-]+):/).flatten }

    refute_empty light
    assert_equal light, dark
  end

  def test_all_text_meets_aa_contrast_in_the_dark
    [*PAGES, page_path(posts.last)].each do |path|
      page = visit_in("dark", path)
      page.css(".submenu-toggle").last.click

      assert_empty low_contrast_text(page), path
    end
  end

  def test_phone_menu_and_search_results_meet_aa_contrast_in_the_dark
    page = visit_in("dark", "articles.html", viewport: PHONE)
    page.at_css("main input").focus.type("θρόμβωση")
    page.at_css(".menu-toggle").click
    sleep 0.05 until page.at_css(".search [role=status]").text.include?("άρθρα")

    assert_empty low_contrast_text(page)
  end

  def test_controls_and_keyboard_focus_stand_out_in_the_dark
    page = visit_in("dark", "articles.html", viewport: PHONE)
    page.at_css("main input").focus

    ratios = run_in(page, <<~JS)
      const against = (selector, property) => { const e = document.querySelector(selector); return contrast(getComputedStyle(e)[property], background(e.parentElement)); };
      return [against(".menu-toggle", "borderTopColor"), against("main input", "borderTopColor"), against("main input", "outlineColor")];
    JS
    ratios.each { |ratio| assert_operator ratio, :>=, CONTROL_CONTRAST }
  end

  def test_browser_parts_such_as_scrollbars_follow_too
    assert_equal "light dark", visit_in("dark", "index.html").evaluate("getComputedStyle(document.documentElement).colorScheme")
  end

  private

  def visit_in(scheme, path, viewport: DESKTOP)
    visit(path, viewport: viewport).tap do |page|
      page.command("Emulation.setEmulatedMedia", features: [{ name: "prefers-color-scheme", value: scheme }])
    end
  end

  def colours(page)
    page.evaluate(<<~JS)
      (() => {
        const style = (selector) => getComputedStyle(document.querySelector(selector));
        return { background: style("body").backgroundColor, text: style("body").color, link: style("main p a:not(.button)").color, button: style("main .button").backgroundColor };
      })()
    JS
  end
end
