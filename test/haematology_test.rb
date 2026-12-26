require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "yaml"

# T-018: the haematology topics as native <details>, which need no script.
class HaematologyTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  PAGE = "haematology.html"
  TOPICS = YAML.load_file(File.join(__dir__, "fixtures/haematology_topics.yml")).freeze
  MINIMUM_TAP_HEIGHT = 44

  def test_page_uses_the_new_layout_without_the_toggle_plugin
    assert document.at('link[href="/assets/css/site.css"]')
    assert_equal "Πότε χρειάζεστε αιματολόγο", text(document, "main h1")
    assert_equal "/haematology", document.at('nav a[aria-current="page"]')&.[]("href")
    assert_empty document.css("[data-plugin-toggle], .toggle")
  end

  def test_page_keeps_its_introduction_and_every_topic_in_order
    topics = document.css("main details").map do |topic|
      title = text(topic, "summary")
      { "title" => title, "text" => topic.text.split.join(" ").delete_prefix(title).strip }
    end

    assert_includes document.at("main").text.split.join(" "), "Ο αιματολόγος είναι ο εξειδικευμένος ιατρός που μπορεί να διερευνήσει"
    assert_equal TOPICS, topics
  end

  def test_only_the_first_topic_starts_open
    page = visit(PAGE, viewport: DESKTOP)

    assert_equal [true] + [false] * (TOPICS.size - 1), open_states(page)
  end

  def test_topics_open_and_close_with_a_click
    page = visit(PAGE, viewport: DESKTOP)
    summary = scroll_to(summaries(page).last)

    summary.click
    assert open_states(page).last
    summary.click
    refute open_states(page).last
  end

  def test_topics_open_with_the_keyboard
    page = visit(PAGE, viewport: DESKTOP)
    summaries(page).last.focus
    page.keyboard.type(:Enter)

    assert open_states(page).last
  end

  def test_topics_open_without_javascript
    page = visit(PAGE, viewport: PHONE, javascript: false)
    scroll_to(summaries(page).last).click

    assert open_states(page).last
  end

  def test_topics_are_easy_to_tap_and_fit_on_a_phone
    page = visit(PAGE, viewport: PHONE)
    summaries(page).each do |summary|
      assert_operator summary.evaluate("this.offsetHeight"), :>=, MINIMUM_TAP_HEIGHT, summary.text
    end
    page.execute("document.querySelectorAll('main details').forEach((topic) => { topic.open = true; })")

    assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width]
  end

  private

  def document
    @document ||= parse(site_file(PAGE))
  end

  def summaries(page)
    page.css("main summary").tap { |found| assert_equal TOPICS.size, found.size, "Topics on the page" }
  end

  def open_states(page)
    page.evaluate("[...document.querySelectorAll('main details')].map((topic) => topic.open)")
  end
end
