require_relative "test_helper"
require_relative "articles_helper"
require "yaml"

# T-009: nine articles were published twice, once per category. Each is now one article in both.
class MergedArticlesTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  MERGED = YAML.load_file(File.join(__dir__, "fixtures/merged_articles.yml")).freeze
  CORRECTED = {
    "Θρόμβωση από αντιπηκτικά!!! Μπορεί να συμβεί;;;" => "η ουσία fondaparinux (Arixtra). Επομένως",
    "Φορείς αιμορροφιλίας και προγεννητικός έλεγχος" => '"βεντούζα").',
    "Αντιπηκτική αγωγή στην κύηση" => "άλλη θρομβοφιλία, χωρίς προηγούμενο ατομικό ιστορικό φλεβοθρόμβωσης, αλλά"
  }.freeze

  def test_no_title_is_used_twice
    repeated = posts.map { |post| post.data["title"].split.join(" ") }.tally.select { |_, times| times > 1 }

    assert_empty repeated
  end

  def test_first_publication_keeps_its_address_and_date
    MERGED.each do |article|
      page = content_pages[article["kept"]] || flunk("Missing #{article["kept"]}")

      assert_equal article["title"], text(page, "article h1")
      assert_equal article["kept"][%r{\d{4}/\d{2}/\d{2}}].tr("/", "-"), page.at("article time")["datetime"][0, 10]
    end
  end

  def test_second_address_redirects_to_the_first
    MERGED.each do |article|
      target = parse(site_file(article["moved"])).at('meta[http-equiv="refresh"]')&.[]("content")

      assert_equal "0; url=https://haematologist.gr/#{article["kept"]}", decode(target), article["moved"]
    end
  end

  def test_article_shows_a_link_to_both_categories
    MERGED.each do |article|
      links = content_pages.fetch(article["kept"]).css("article header a").to_h { |link| [link.text.strip, decode(link["href"])] }

      assert_equal article["categories"].to_h { |name| [name, "/categories/#{name}"] }, links
    end
  end

  def test_article_is_listed_once_in_both_categories
    MERGED.each do |article|
      article["categories"].each do |name|
        addresses = content_pages.fetch("categories/#{name}.html").css(".article-list a").map { |link| decode(link["href"]) }

        assert_equal 1, addresses.count("/#{article["kept"]}"), "#{article["title"]} in #{name}"
        refute_includes addresses, "/#{article["moved"]}"
      end
    end
  end

  def test_the_better_text_is_kept
    CORRECTED.each do |title, passage|
      article = MERGED.find { |merged| merged["title"] == title }

      assert_includes content_pages.fetch(article["kept"]).at("article .prose").text.tr("“”", '"').split.join(" "), passage
    end
  end
end
