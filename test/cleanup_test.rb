require_relative "test_helper"

# T-022: the Porto template is gone, and no unused design file is left behind.
class CleanupTest < Minitest::Test
  include SiteHelper

  PORTO = %w[
    assets/vendor assets/video assets/css/skins assets/css/fonts assets/css/custom.css assets/css/theme*.css
    assets/js/custom.js assets/js/theme*.js assets/js/views assets/img/patterns assets/img/slides
    _layouts/home.html _includes/header.html _includes/footer.html _includes/page-header.html _includes/social-icons.html
  ].freeze
  LICENCE = "assets/fonts/OFL.txt"

  def test_porto_files_are_gone
    assert_empty PORTO.flat_map { |pattern| project_files(pattern) }
  end

  def test_every_design_file_is_used
    assert_empty design_files - used_paths - [LICENCE]
  end

  def test_every_layout_and_include_is_used
    layouts = project_files("_layouts/*").reject { |path| templates.match?(/^\s*layout: *"?#{File.basename(path, ".html")}"?\s*$/) }
    includes = project_files("_includes/*").reject { |path| templates.match?(/include #{Regexp.escape(File.basename(path))}\s/) }

    assert_empty layouts + includes
  end

  def test_files_named_in_the_stylesheet_exist
    missing = stylesheet_paths.reject { |path| File.exist?(File.join(ROOT, path)) }

    refute_empty stylesheet_paths
    assert_empty missing
  end

  def test_settings_no_longer_mention_the_template
    refute_includes File.read(File.join(ROOT, "_config.yml")), "assets/vendor"
  end

  private

  def project_files(pattern)
    Dir.glob(pattern, base: ROOT)
  end

  def design_files
    project_files("assets/{css,fonts,img,js,vendor,video}/**/*").select { |path| File.file?(File.join(ROOT, path)) }.map { |path| path.sub(/\.scss\z/, ".css") }
  end

  def used_paths
    addresses = content_pages.values.flat_map { |doc| doc.css("[href], [src]").map { |node| node["href"] || node["src"] } }
    addresses.uniq.map { |address| address.delete_prefix("/") } + stylesheet_paths
  end

  def stylesheet_paths
    addresses = site_file("assets/css/site.css").scan(/url\(["']?([^"')]+)/).flatten.uniq
    addresses.map { |address| File.expand_path(address, "/assets/css").delete_prefix("/") }
  end

  # Everything that can name a layout or an include.
  def templates
    @templates ||= project_files("{_config.yml,**/*.{html,md,markdown}}")
      .reject { |path| path.start_with?("_site/", "_test_site/", "vendor/", "docs/", "assets/") }
      .map { |path| File.read(File.join(ROOT, path)) }.join("\n")
  end
end
