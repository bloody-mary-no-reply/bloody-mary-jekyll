require_relative "test_helper"
require_relative "articles_helper"

# T-037: spaces after punctuation in the articles, checked on the text a visitor reads.
class SpacingTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  # Correct without a space: "ό,τι", dotted abbreviations and addresses.
  ALLOWED = /ό,τι|κ\.ά|(?<!\p{L})(?:\p{L}\.){2,}|https?:\S+|www\.\S+|\S+@\S+/i
  PREVENTIVE_RANGE = "ΠΡΟΦΥΛΑΚΤΙΚΑ ΟΡΙΑ : 0.2-0.4 IU/ml"

  def test_a_space_follows_punctuation
    assert_empty matches(/[\p{L}\d%)»"”][.,;:!?]+["“«(]?\p{L}.{0,15}/)
  end

  def test_a_space_separates_brackets_from_words
    assert_empty matches(/\p{L}{2,}\(\p{L}.{0,15}|\)\p{L}.{0,15}/)
  end

  def test_a_space_comes_before_a_numbered_point
    assert_empty matches(/[\p{L})][,;:]\d+\. .{0,15}/)
  end

  def test_whatever_is_written_with_a_comma_and_no_space
    assert_empty matches(/(?<!\p{L})ό(?:\.|[.,] )τι(?!\p{L}).{0,15}/i)
    assert_operator texts.values.join.scan("ό,τι").size, :>=, 6
  end

  def test_numbers_and_doses_are_intact
    assert_empty matches(/\d\.-\d.{0,15}/)
    assert_equal 2, texts.values.count { |text| text.include?(PREVENTIVE_RANGE) }
    ["130,000-150,000/μL", "2.5-3.5", "13.2 και 12.2 g/dL", "1:1000 κυήσεις"].each do |number|
      assert texts.values.any? { |text| text.include?(number) }, number
    end
  end

  # Latin letters that look Greek spoil searches. "μL" is a unit, not a Greek word.
  def test_greek_words_have_no_latin_letters
    assert_empty matches(/(?<![\p{L}\d-])(?!μ[Ll](?!\p{L}))(?:[A-Za-z]+\p{Greek}+|\p{Greek}+[A-Za-z]+|[HOo](?= \p{Greek})).{0,15}/)
  end

  private

  def matches(pattern)
    texts.transform_values { |text| text.gsub(ALLOWED, " ").scan(pattern) }.reject { |_, found| found.empty? }
  end

  def texts
    @texts ||= posts.to_h { |post| [built_path(post), article_text(content_pages.fetch(built_path(post)))] }
  end

  def article_text(page)
    "#{text(page, "article h1")}\n#{text(page, "article .prose")}"
  end
end
