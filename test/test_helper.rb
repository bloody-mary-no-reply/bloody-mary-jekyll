require "minitest/autorun"
require "nokogiri"

# Shared access to the built site. Tests run against an already built _test_site (bin/test builds it first).
module SiteHelper
  ROOT = File.expand_path("..", __dir__)
  SITE = File.join(ROOT, "_test_site")

  def site_file(path)
    File.read(File.join(SITE, path))
  end

  def html_pages
    @html_pages ||= Dir.glob("**/*.html", base: SITE).to_h { |path| [path, site_file(path)] }
  end

  def pages_matching(pattern)
    html_pages.select { |_, html| html.match?(pattern) }.keys
  end

  # Every page a visitor can land on: skips redirect stubs and Google's raw verification file.
  def content_pages
    @content_pages ||= html_pages
      .reject { |path, html| path.start_with?("google") || html.include?('http-equiv="refresh"') }
      .transform_values { |html| parse(html) }
  end

  def parse(html)
    Nokogiri::HTML(html)
  end
end
