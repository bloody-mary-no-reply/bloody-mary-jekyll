require_relative "test_helper"
require "fileutils"
require "open3"
require "rexml/document"
require "tmpdir"
require "yaml"

# T-033: Jekyll 4 on one pinned Ruby, tested and deployed to GitHub Pages by GitHub Actions.
class InfrastructureTest < Minitest::Test
  include SiteHelper

  PRODUCTION_REF = "refs/heads/gh-pages"

  def test_tests_run_on_the_pinned_ruby
    assert_match(/\A\d+\.\d+\z/, pinned_ruby)
    assert_equal pinned_ruby, RUBY_VERSION[/\A\d+\.\d+/]
  end

  def test_local_setup_accepts_the_pinned_ruby
    output, status = source_ruby_env(homebrew_ruby: "#{pinned_ruby}.1")

    assert status.success?, output
  end

  # Homebrew can leave ruby@X.Y pointing at a different version, as it did with ruby@3.3 and Ruby 4.0.
  def test_local_setup_rejects_another_ruby_and_says_what_to_install
    output, status = source_ruby_env(homebrew_ruby: "9.9.9")

    refute status.success?, "Ruby 9.9.9 was accepted"
    assert_includes output, "9.9.9"
    assert_includes output, "brew install ruby@#{pinned_ruby}"
  end

  def test_site_is_built_with_jekyll_4_without_the_github_pages_gem
    generator = REXML::Document.new(site_file("feed.xml")).root.elements["generator"]

    assert_match(/\A4\./, generator.attributes["version"])
    refute_match(/^    github-pages \(/, root_file("Gemfile.lock"))
  end

  def test_workflows_take_the_ruby_version_from_the_pin
    ruby_steps = jobs.values.flat_map { |job| steps_using(job, "ruby/setup-ruby") }

    refute_empty ruby_steps
    assert_empty ruby_steps.select { |step| step.fetch("with", {}).key?("ruby-version") }
  end

  def test_only_tested_production_pushes_are_deployed
    condition = deploy_job["if"].to_s

    assert_includes condition, PRODUCTION_REF
    assert_includes condition, "push"
    assert Array(deploy_job["needs"]).any? { |name| runs_tests?(jobs.fetch(name)) }, "deploy does not wait for bin/test"
  end

  def test_deploy_job_may_publish_to_github_pages
    assert_equal "write", deploy_job.dig("permissions", "pages")
    assert_equal "write", deploy_job.dig("permissions", "id-token")
    assert_equal "github-pages", Hash(deploy_job["environment"])["name"]
  end

  private

  def root_file(path)
    File.read(File.join(ROOT, path))
  end

  def pinned_ruby
    root_file(".ruby-version").strip
  end

  def jobs
    @jobs ||= Dir[File.join(ROOT, ".github/workflows/*.yml")].map { |file| YAML.load_file(file)["jobs"] }.reduce({}, :merge)
  end

  def deploy_job
    jobs.values.find { |job| steps_using(job, "actions/deploy-pages").any? } || flunk("No job uses actions/deploy-pages")
  end

  def steps_using(job, action)
    job.fetch("steps", []).select { |step| step["uses"].to_s.start_with?("#{action}@") }
  end

  def runs_tests?(job)
    job.fetch("steps", []).any? { |step| step["run"].to_s.include?("bin/test") }
  end

  # Sources bin/ruby-env.sh with stand-ins for brew, ruby and bundle, so nothing is installed.
  def source_ruby_env(homebrew_ruby:)
    Dir.mktmpdir do |dir|
      write_stub(dir, "brew", "echo #{dir}")
      write_stub(dir, "bundle", "exit 0")
      write_stub(dir, "ruby", "echo #{homebrew_ruby}")
      Open3.capture2e(stub_environment(dir), "bash", "-c", "set -euo pipefail; source bin/ruby-env.sh", chdir: ROOT)
    end
  end

  def stub_environment(dir)
    { "CI" => nil, "PATH" => "#{dir}/bin:#{ENV.fetch("PATH")}" }
  end

  def write_stub(dir, name, body)
    path = File.join(dir, "bin", name)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "#!/bin/sh\n#{body}\n")
    File.chmod(0o755, path)
  end
end
