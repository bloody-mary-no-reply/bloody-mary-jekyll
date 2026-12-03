require "minitest/autorun"
require "nokogiri"

# Shared access to the built site. Tests run against an already built _site (bin/test builds it first).
module SiteHelper
  ROOT = File.expand_path("..", __dir__)
  SITE = File.join(ROOT, "_site")

  def site_file(path)
    File.read(File.join(SITE, path))
  end

  def html_pages
    @html_pages ||= Dir.glob("**/*.html", base: SITE).to_h { |path| [path, site_file(path)] }
  end

  def pages_matching(pattern)
    html_pages.select { |_, html| html.match?(pattern) }.keys
  end
end
