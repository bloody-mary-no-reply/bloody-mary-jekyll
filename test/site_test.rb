require "minitest/autorun"
require "html-proofer"
require "rexml/document"
require "uri"

# Safety net for the redesign. Runs against an already built _site (bin/test builds it first).
class SiteTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  SITE = File.join(ROOT, "_site")
  BASELINE = File.join(__dir__, "fixtures", "baseline_paths.txt")

  def test_baseline_covers_every_article_and_publication
    assert_operator baseline_paths.size, :>=, 192
    assert_equal post_sources.size, baseline_paths.count { |path| article?(path) }
  end

  def test_every_baseline_path_is_still_published
    missing = baseline_paths.reject { |path| File.exist?(File.join(SITE, path)) }

    assert_empty missing, "Published paths that disappeared:\n#{missing.join("\n")}"
  end

  def test_every_post_is_published
    published = Dir.glob("**/*.html", base: SITE).count { |path| article?(path) }

    assert_equal post_sources.size, published
  end

  def test_internal_links_resolve
    assert_no_proofer_failures(checks: ["Links"])
  end

  def test_internal_images_resolve
    assert_no_proofer_failures(checks: ["Images"])
  end

  def test_feed_and_sitemap_are_valid_xml
    %w[feed.xml sitemap.xml].each do |file|
      document = REXML::Document.new(File.read(File.join(SITE, file)))

      refute_nil document.root, "#{file} has no root element"
    end
  end

  def test_sitemap_lists_every_post
    sitemap = File.read(File.join(SITE, "sitemap.xml"))
    locations = sitemap.scan(%r{<loc>(.*?)</loc>}).flatten.map { |url| URI.decode_www_form_component(url) }

    assert_equal post_sources.size, locations.count { |url| article?(url) }
  end

  private

  def baseline_paths
    @baseline_paths ||= File.readlines(BASELINE, chomp: true).reject(&:empty?)
  end

  def post_sources
    Dir.glob(File.join(ROOT, "_posts", "*.md"))
  end

  def article?(path)
    path.match?(%r{/\d{4}/\d{2}/\d{2}/.+})
  end

  def assert_no_proofer_failures(checks:)
    failures = proofer_failures(checks)

    assert failures.empty?, "#{failures.size} distinct #{checks.join(", ")} failures:\n#{summarise(failures)}"
  end

  def proofer_failures(checks)
    proofer = HTMLProofer.check_directory(SITE, checks: checks, disable_external: true, log_level: :fatal)
    begin
      proofer.run
    rescue SystemExit
      # HTMLProofer exits when it finds failures; they are reported by the caller's assertion.
    end
    proofer.failed_checks.map(&:description).tally
  end

  def summarise(failures)
    failures.sort_by { |_, count| -count }.map { |description, count| "#{count}x #{description}" }.join("\n")
  end
end
