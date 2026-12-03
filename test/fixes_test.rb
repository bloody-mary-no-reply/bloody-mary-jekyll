require_relative "test_helper"

# Phase 1: defects that must stay fixed, whatever the design.
class FixesTest < Minitest::Test
  include SiteHelper

  def test_site_uses_a_single_contact_email
    addresses = html_pages.values.flat_map { |html| html.scan(/href="mailto:([^"?]+)/).flatten }.uniq

    assert_equal 1, addresses.size, "Contact addresses in use: #{addresses.join(", ")}"
  end

  def test_no_link_has_an_empty_href
    offenders = html_pages.select { |_, html| Nokogiri::HTML(html).css("a[href]").any? { |a| a["href"].strip.empty? } }

    assert_empty offenders.keys
  end

  def test_about_redirects_to_cv
    about = site_file("about/index.html")

    assert_match %r{<meta http-equiv="refresh" content="0; url=(https://haematologist\.gr)?/cv(\.html|/)?">}, about
  end

  def test_no_page_loads_addthis
    assert_empty pages_matching(/addthis/i)
  end

  def test_no_liquid_leaks_into_pages
    assert_empty pages_matching(/\{%|%\}|\{\{|\}\}/)
  end

  def test_pages_allow_zooming
    assert_empty pages_matching(/user-scalable=no|maximum-scale=1(\.0)?\b/)
  end

  def test_no_page_references_the_missing_landing_video
    assert_empty pages_matching(/landing\.mp4/)
  end
end
