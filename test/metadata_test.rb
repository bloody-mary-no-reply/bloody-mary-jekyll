require_relative "test_helper"

# Phase 2: metadata for search engines, social previews and feed readers.
class MetadataTest < Minitest::Test
  include SiteHelper

  DOMAIN = "https://haematologist.gr"
  GOOGLE_VERIFICATION = "HRY0aj8KVe1JdBgQxVkTUK8pQG0H99owJdNOKtuY6jg"

  def test_every_page_is_declared_greek
    offenders = content_pages.reject { |_, doc| doc.at("html")&.[]("lang") == "el" }

    assert_empty offenders.keys
  end

  # Articles are left out: 14 article titles are used twice in _posts (a content decision, see PLAN.md).
  def test_every_section_page_has_its_own_title
    section_pages = content_pages.reject { |path, _| path.match?(%r{/\d{4}/\d{2}/\d{2}/}) }
    duplicates = section_pages.group_by { |_, doc| doc.title.to_s.strip }.select { |_, pages| pages.size > 1 }

    assert_empty duplicates.transform_values { |pages| pages.map(&:first) }
  end

  def test_every_page_has_a_description_and_social_preview
    offenders = content_pages.reject do |_, doc|
      meta(doc, "name", "description") && meta(doc, "property", "og:title") && meta(doc, "property", "og:url")
    end

    assert_empty offenders.keys
  end

  def test_no_template_placeholders_remain
    assert_empty pages_matching(/Porto|okler\.net|HTML5 Template|Your awesome title|jekyllrb/)
  end

  def test_urls_are_absolute_to_the_domain
    sitemap_urls = site_file("sitemap.xml").scan(%r{<loc>(.*?)</loc>}).flatten
    preview_urls = content_pages.values.map { |doc| meta(doc, "property", "og:url") }

    assert_empty (sitemap_urls + preview_urls).compact.reject { |url| url.start_with?("#{DOMAIN}/") }
  end

  def test_feed_is_discoverable
    home = parse(site_file("index.html"))

    refute_nil home.at('link[rel="alternate"][type="application/atom+xml"]')
  end

  def test_google_search_console_verification_is_kept
    home = parse(site_file("index.html"))

    assert_equal GOOGLE_VERIFICATION, meta(home, "name", "google-site-verification")
  end

  private

  # Every page a visitor can land on: skips redirect stubs and Google's raw verification file.
  def content_pages
    @content_pages ||= html_pages
      .reject { |path, html| path.start_with?("google") || html.include?('http-equiv="refresh"') }
      .transform_values { |html| parse(html) }
  end

  def parse(html)
    Nokogiri::HTML(html)
  end

  def meta(doc, attribute, name)
    doc.at(%(meta[#{attribute}="#{name}"]))&.[]("content")&.then { |content| content.strip.empty? ? nil : content }
  end
end
