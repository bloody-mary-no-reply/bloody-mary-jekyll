require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "yaml"

# T-020: the contact page. Email only: no form, address or map.
class ContactTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  PAGE = "contact.html"
  INVITATION = "Μπορείτε να επικοινωνήσετε μαζί μου για οποιοδήποτε θέμα ή ερώτηση μέσω e-mail."
  MINIMUM_TAP_HEIGHT = 44

  def test_page_uses_the_new_layout_and_is_marked_in_the_menu
    assert document.at('link[href="/assets/css/site.css"]')
    assert_equal "Επικοινωνία", text(document, "main h1")
    assert_equal "/contact", document.at('nav a[aria-current="page"]')&.[]("href")
  end

  def test_page_invites_visitors_to_write
    assert_includes document.at("main")&.text.to_s.split.join(" "), INVITATION
  end

  def test_email_from_the_settings_is_a_button
    email = YAML.load_file(File.join(ROOT, "_config.yml"))["email"]
    button = document.at("main a.button") || flunk("No button")

    assert_equal "mailto:#{email}", button["href"]
    assert_equal email, button.text.strip
  end

  def test_page_has_no_form_or_map
    assert document.at("main")
    assert_empty document.css("main form, main iframe, main address")
  end

  def test_button_is_easy_to_tap_and_the_page_fits_on_a_phone
    page = visit(PAGE, viewport: PHONE)
    button = page.at_css("main a.button") || flunk("No button")

    assert_operator button.evaluate("this.offsetHeight"), :>=, MINIMUM_TAP_HEIGHT
    assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width]
  end

  private

  def document
    @document ||= parse(site_file(PAGE))
  end
end
