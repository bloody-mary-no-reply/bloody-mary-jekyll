require_relative "test_helper"
require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

# T-034: bin/test builds into its own folder, so it can run while bin/serve is up.
class TestBuildTest < Minitest::Test
  include SiteHelper

  PREVIEW = "_site"
  TEST_BUILD = File.basename(SITE)

  def test_tests_read_their_own_build
    refute_equal PREVIEW, TEST_BUILD
  end

  def test_bin_test_builds_from_scratch_and_leaves_the_preview_alone
    run_script("bin/test") do |dir, commands|
      build = commands.lines.grep(/jekyll build/).first.to_s

      assert_match(/--destination #{TEST_BUILD}\b/, build)
      assert_includes build, "--disable-disk-cache"
      assert_path_exists File.join(dir, PREVIEW, "index.html")
      refute_path_exists File.join(dir, TEST_BUILD, "index.html")
    end
  end

  # Jekyll only ignores a folder that exists when the server starts.
  def test_bin_serve_makes_the_test_folder_before_it_starts
    run_script("bin/serve", builds: []) do |dir, commands|
      assert_includes commands, "jekyll serve"
      assert_path_exists File.join(dir, TEST_BUILD)
    end
  end

  def test_the_tested_build_is_the_one_deployed
    steps = YAML.load_file(File.join(ROOT, ".github/workflows/pages.yml")).dig("jobs", "test", "steps")
    upload = steps.find { |step| step["uses"].to_s.start_with?("actions/upload-pages-artifact@") }

    assert_equal TEST_BUILD, upload.dig("with", "path")
  end

  def test_the_preview_and_git_ignore_the_test_build
    assert_includes YAML.load_file(File.join(ROOT, "_config.yml"))["exclude"], "#{TEST_BUILD}/"
    assert_includes File.readlines(File.join(ROOT, ".gitignore"), chomp: true), TEST_BUILD
  end

  private

  # Runs a script in an empty project holding old builds, with a stand-in for bundle that prints its arguments.
  def run_script(script, builds: [PREVIEW, TEST_BUILD])
    Dir.mktmpdir do |dir|
      FileUtils.cp_r(File.join(ROOT, "bin"), dir)
      builds.each { |build| write(dir, "#{build}/index.html", "old") }
      File.chmod(0o755, write(dir, "stubs/bundle", "#!/bin/sh\necho \"$@\"\n"))
      output, = Open3.capture2e({ "CI" => "1", "PATH" => "#{dir}/stubs:#{ENV.fetch("PATH")}" }, script, chdir: dir)
      yield dir, output
    end
  end

  def write(dir, path, content)
    File.join(dir, path).tap do |file|
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, content)
    end
  end
end
