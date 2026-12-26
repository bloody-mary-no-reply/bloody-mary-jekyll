require_relative "test_helper"
require_relative "browser_helper"
require_relative "contrast_helper"
require "json"

# T-013: a clear red accent on calm neutrals, readable by everyone (WCAG AA).
class ColourTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ContrastHelper

  PAGE = "404.html"
  ACCENT = "rgb(185, 28, 28)"
  SAMPLE = <<~HTML.freeze
    <div class="prose">
      <h1>Τίτλος</h1>
      <p class="meta">18 Ιουλίου 2015</p>
      <p>Κείμενο με <a id="link" href="/cv">σύνδεσμο</a>.</p>
      <p><a id="button" class="button" href="/cv">Βιογραφικό</a></p>
    </div>
  HTML

  def test_links_buttons_and_the_current_page_use_the_accent
    page = visit_sample

    assert_equal ACCENT, style(page, "#link", "color")
    assert_equal ACCENT, style(page, "#button", "backgroundColor")
    page.execute("document.querySelector('nav a').setAttribute('aria-current', 'page')")
    assert_equal ACCENT, style(page, "nav a[aria-current]", "color")
  end

  def test_all_text_meets_aa_contrast_on_desktop_with_a_submenu_open
    page = visit_sample
    page.css(".submenu-toggle").last.click

    assert_empty low_contrast_text(page)
  end

  def test_all_text_meets_aa_contrast_on_phones_with_the_menu_open
    page = visit_sample(viewport: PHONE)
    page.at_css(".menu-toggle").click

    assert_empty low_contrast_text(page)
  end

  def test_menu_button_outline_stands_out
    page = visit_sample(viewport: PHONE)
    ratio = run_in(page, "const e = document.querySelector('.menu-toggle'); return contrast(getComputedStyle(e).borderTopColor, background(e.parentElement));")

    assert_operator ratio, :>=, CONTROL_CONTRAST
  end

  def test_links_in_running_text_are_underlined_not_just_coloured
    assert_includes style(visit_sample, "#link", "textDecorationLine"), "underline"
  end

  def test_keyboard_focus_is_clearly_outlined
    page = visit_sample
    page.keyboard.type(:Tab)
    outline = run_in(page, <<~JS)
      const style = getComputedStyle(document.activeElement);
      return { width: parseFloat(style.outlineWidth), line: style.outlineStyle, contrast: contrast(style.outlineColor, background(document.activeElement.parentElement)) };
    JS

    assert_equal "solid", outline["line"]
    assert_operator outline["width"], :>=, 2
    assert_operator outline["contrast"], :>=, CONTROL_CONTRAST
  end

  def test_colours_are_defined_in_one_place
    offenders = Dir.glob(File.join(ROOT, "_sass/*.scss")).reject { |file| file.end_with?("_colours.scss") }
      .select { |file| File.read(file).match?(/#\h{3,8}\b|rgba?\(|hsla?\(/) }

    assert_path_exists File.join(ROOT, "_sass/_colours.scss")
    assert_empty offenders.map { |file| File.basename(file) }
  end

  private

  def visit_sample(viewport: DESKTOP)
    visit(PAGE, viewport: viewport).tap { |page| page.execute("document.querySelector('main').innerHTML = #{SAMPLE.to_json}") }
  end

  def style(page, selector, property)
    page.evaluate("getComputedStyle(document.querySelector(#{selector.to_json})).#{property}")
  end
end
