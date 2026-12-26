require_relative "test_helper"
require_relative "browser_helper"
require "json"
require "uri"

# T-012: Noto Sans, served from our own site, set for comfortable reading.
class TypographyTest < Minitest::Test
  include SiteHelper
  include BrowserHelper

  PAGE = "404.html"
  FONT = "Noto Sans"
  FONT_BUDGET = 100 * 1024
  LONG_WORDS = "Ηλεκτροεγκεφαλογραφήματος ωτορινολαρυγγολογικός παθολογική ανοσοκαθήλωση"

  def test_menu_heading_text_and_footer_use_the_font
    page = visit(PAGE, viewport: DESKTOP)

    ["nav a", "main h1", "main p", "main strong", "footer p"].each do |selector|
      assert_equal [FONT], fonts_drawing(page, selector), selector
    end
  end

  def test_font_draws_every_character_in_the_articles
    page = visit(PAGE, viewport: DESKTOP)
    ["<p>", "<p><strong>"].each do |tags|
      insert(page, %(#{tags}<span id="sample">#{article_characters}</span>))

      assert_equal [FONT], fonts_drawing(page, "#sample"), "with #{tags}"
    end
  end

  def test_new_pages_contact_no_other_site
    page = visit(PAGE, viewport: DESKTOP)
    wait_for_fonts(page)
    hosts = page.network.traffic.filter_map { |exchange| exchange.request&.url }.map { |url| URI(url).host }

    assert_equal ["127.0.0.1"], hosts.uniq
  end

  def test_font_files_are_small_and_come_with_their_licence
    files = Dir.glob(File.join(SITE, "assets/fonts/*.woff2"))

    refute_empty files
    assert_operator files.sum { |file| File.size(file) }, :<=, FONT_BUDGET
    assert_match(/SIL OPEN FONT LICENSE/i, site_file("assets/fonts/OFL.txt"))
  end

  def test_text_stays_readable_while_the_font_loads
    faces = site_file("assets/css/site.css").scan(/@font-face\s*\{.*?\}/m)

    refute_empty faces
    assert_empty faces.reject { |face| face.match?(/font-display:\s*swap/) }
  end

  def test_article_lines_are_about_70_characters_long
    page = visit(PAGE, viewport: DESKTOP)
    insert(page, %(<div class="prose"><p id="sample">#{"Η θρομβοφιλία στην κύηση και η αντιπηκτική αγωγή. " * 40}</p></div>))
    wait_for_fonts(page)

    assert_includes 60..80, characters_per_line(page, "#sample")
  end

  def test_phone_text_is_large_enough_and_long_words_fit
    page = visit(PAGE, viewport: PHONE)
    insert(page, %(<div class="prose"><h1>#{LONG_WORDS}</h1><p id="sample">#{LONG_WORDS}</p></div>))
    wait_for_fonts(page)

    assert_operator page.evaluate("parseFloat(getComputedStyle(document.querySelector('#sample')).fontSize)"), :>=, 16
    assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width]
  end

  private

  # Letters, digits and punctuation used in the posts, without Markdown and HTML syntax.
  def article_characters
    text = Dir.glob(File.join(ROOT, "_posts/*")).map { |file| File.read(file) }.join
    text.unicode_normalize(:nfc).scan(/[[:alnum:]«»–’“”….,;:!?%()\/-]/).uniq.sort.join
  end

  def insert(page, html)
    page.execute("document.querySelector('main').innerHTML = #{html.to_json}")
  end

  def wait_for_fonts(page)
    page.evaluate("document.fonts.ready.then(() => true)")
  end

  # Asks Chrome which fonts it really drew an element with, fallbacks included.
  def fonts_drawing(page, selector)
    wait_for_fonts(page)
    page.command("DOM.enable")
    page.command("CSS.enable")
    root = page.command("DOM.getDocument").dig("root", "nodeId")
    node = page.command("DOM.querySelector", nodeId: root, selector: selector)["nodeId"]
    page.command("CSS.getPlatformFontsForNode", nodeId: node)["fonts"].map { |font| font["familyName"] }.uniq
  end

  def characters_per_line(page, selector)
    page.evaluate(<<~JS)
      (() => {
        const element = document.querySelector("#{selector}");
        const lines = element.offsetHeight / parseFloat(getComputedStyle(element).lineHeight);
        return element.textContent.length / lines;
      })()
    JS
  end
end
