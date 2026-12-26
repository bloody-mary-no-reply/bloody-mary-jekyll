require_relative "test_helper"
require_relative "articles_helper"
require "json"
require "yaml"

# T-032: tells search engines who the doctor is, using only what the homepage shows.
class StructuredDataTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  HOMEPAGE = "index.html"
  ADDRESS = "https://haematologist.gr"
  PRIVATE_OR_UNKNOWN = %w[address telephone birthDate geo openingHours].freeze

  def test_homepage_describes_the_doctor
    assert_equal({
      "@context" => "https://schema.org",
      "@type" => "Person",
      "@id" => "#{ADDRESS}/#person",
      "name" => "Θεώνη Κανελλοπούλου",
      "honorificSuffix" => "MD, PhD",
      "jobTitle" => "Επιμελήτρια Α'",
      "hasOccupation" => { "@type" => "Occupation", "name" => "Αιματολόγος" },
      "worksFor" => { "@type" => "Hospital", "name" => "Ωνάσειο Νοσοκομείο" },
      "knowsAbout" => topics,
      "image" => "#{ADDRESS}/assets/img/theoni-kanellopoulou.jpg",
      "url" => "#{ADDRESS}/",
      "email" => "mailto:theokanel@gmail.com"
    }, person)
  end

  def test_every_detail_is_also_visible_on_the_homepage
    hero = home.at(".hero")

    assert_equal person["name"], text(hero, "h1")
    [person["jobTitle"], person.dig("hasOccupation", "name"), person.dig("worksFor", "name")].each { |detail| assert_includes text(hero, ".hero-title"), detail }
    assert_equal person["image"], "#{ADDRESS}#{hero.at("img")["src"]}"
    assert home.at(%(footer a[href="#{person["email"]}"]))
  end

  def test_no_address_or_medical_practice_is_claimed
    content_pages.each do |path, page|
      blocks(page).each do |block|
        refute_includes %w[Physician MedicalBusiness MedicalClinic LocalBusiness], block["@type"], path
        assert_empty block.keys & PRIVATE_OR_UNKNOWN, path
      end
    end
  end

  def test_structured_data_is_valid_everywhere_and_the_doctor_is_described_once
    described = content_pages.select { |_, page| blocks(page).any? { |block| block["@type"] == "Person" } }

    content_pages.each { |path, page| refute_empty blocks(page), path }
    assert_equal [HOMEPAGE], described.keys
  end

  private

  def home
    content_pages.fetch(HOMEPAGE)
  end

  def person
    blocks(home).find { |block| block["@type"] == "Person" } || flunk("The doctor is not described")
  end

  def topics
    home.css(".expertise a").map { |link| link.text.strip }
  end

  def blocks(page)
    page.css('script[type="application/ld+json"]').map { |script| JSON.parse(script.text) }
  end
end
