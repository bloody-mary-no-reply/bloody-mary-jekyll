require_relative "test_helper"
require_relative "browser_helper"
require "jekyll"
require "uri"

# T-017: every article on the new layout, in one centred column.
class ArticleTest < Minitest::Test
  include SiteHelper
  include BrowserHelper

  JOB_TITLE = "Επιμελήτρια Α', Ωνάσειο Νοσοκομείο"
  MONTHS = %w[Ιανουαρίου Φεβρουαρίου Μαρτίου Απριλίου Μαΐου Ιουνίου Ιουλίου Αυγούστου Σεπτεμβρίου Οκτωβρίου Νοεμβρίου Δεκεμβρίου].freeze
  WORDS_PER_MINUTE = 200

  def self.posts
    @posts ||= Jekyll::Site.new(Jekyll.configuration("source" => SiteHelper::ROOT, "quiet" => true)).tap(&:read).posts.docs
  end

  def test_every_article_uses_the_new_layout
    offenders = each_article.reject { |_, doc| doc.at('link[href="/assets/css/site.css"]') && doc.css("main article").one? }

    assert_equal 120, each_article.size
    assert_empty titles(offenders)
  end

  def test_articles_open_with_their_category_title_and_greek_date
    each_article do |post, doc|
      date = post.date

      assert_equal post.data["title"].split.join(" "), text(doc, "article h1"), post.url
      assert_equal "/categories/#{category(post)}", decode(doc.at("article header a")&.[]("href")), post.url
      assert_equal date.strftime("%Y-%m-%d"), doc.at("article header time")&.[]("datetime").to_s[0, 10], post.url
      assert_equal "#{date.day} #{MONTHS[date.month - 1]} #{date.year}", text(doc, "article header time"), post.url
    end
  end

  def test_reading_time_matches_the_length_of_the_article
    each_article do |post, doc|
      minutes = (doc.at("article .prose").text.split.size / WORDS_PER_MINUTE.to_f).ceil
      expected = minutes == 1 ? "1 λεπτό ανάγνωσης" : "#{minutes} λεπτά ανάγνωσης"

      assert_equal expected, text(doc, "article header .reading-time"), post.url
    end
  end

  def test_related_articles_share_the_category_and_are_never_the_same_article
    by_url = self.class.posts.to_h { |post| [decode(post.url), post] }
    each_article do |post, doc|
      related = doc.css(".related a").map { |link| by_url.fetch(decode(link["href"])) }

      assert_includes 1..3, related.size, post.url
      assert_equal [category(post)], related.map { |other| category(other) }.uniq, post.url
      assert_equal related.size + 1, [post, *related].map { |other| other.data["title"].strip }.uniq.size, "Repeated article in #{post.url}"
    end
  end

  def test_author_box_shows_who_wrote_the_article
    each_article do |post, doc|
      author = doc.at("article .author") || flunk("No author box in #{post.url}")

      assert_includes author.text, post.data["author"]
      assert_includes author.text, JOB_TITLE
      assert author.at('a[href="/cv"]'), post.url
      assert_equal post.data["author"], author.at("img")&.[]("alt"), post.url
    end
  end

  def test_article_is_a_centred_column_on_desktop
    page = visit(page_path(self.class.posts.last), viewport: DESKTOP)
    left, right = page.evaluate(<<~JS)
      (() => {
        const box = document.querySelector("main article .prose").getBoundingClientRect();
        return [box.left, document.documentElement.clientWidth - box.right];
      })()
    JS

    assert_in_delta left, right, 1
    assert_operator left, :>, 200
  end

  def test_articles_with_the_longest_words_fit_on_a_phone
    longest_word = ->(string) { string.scan(/[[:alnum:]]+/).map(&:length).max }
    samples = [self.class.posts.max_by { |post| longest_word[post.data["title"]] }, self.class.posts.max_by { |post| longest_word[post.content] }]

    samples.uniq.each do |post|
      page = visit(page_path(post), viewport: PHONE)
      assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width], post.url
    end
  end

  private

  def each_article(&block)
    @articles ||= self.class.posts.to_h { |post| [post, parse(site_file(built_path(post)))] }
    block ? @articles.each(&block) : @articles
  end

  def built_path(post)
    post.destination(SITE).delete_prefix("#{SITE}/")
  end

  def page_path(post)
    URI::DEFAULT_PARSER.escape(built_path(post))
  end

  def category(post)
    post.data["categories"].first
  end

  def titles(articles)
    articles.map { |post, _| post.data["title"] }
  end

  def text(doc, selector)
    doc.at(selector)&.text.to_s.split.join(" ")
  end

  def decode(url)
    URI.decode_www_form_component(url.to_s)
  end
end
