require_relative "test_helper"
require_relative "articles_helper"

# T-039: citations and PDFs in the publications list.
class PublicationsTest < Minitest::Test
  include SiteHelper
  include ArticlesHelper

  PAGES = %w[publications.html announcements.html presentations.html].freeze

  def test_no_pdf_is_offered_for_two_entries
    files = PAGES.flat_map { |path| content_pages.fetch(path).css(".reference-list a").map { |link| link["href"] } }

    refute_empty files
    assert_empty files.tally.select { |_, times| times > 1 }
  end

  def test_the_spur_cells_paper_is_listed_without_a_pdf
    entry = publication("Presence of spur cells")

    assert_equal "J Gastroenterol Hepatol. 2014; 29 (4): 830-4", text(entry, ".source")
    assert_nil entry.at("a")
  end

  def test_corrected_citations_match_their_pdfs
    bevacizumab = publication("Bevacizumab in the treatment")
    myelodysplasia = publication("Myelodysplasia and autoimmunity")

    assert_equal "Expert Opin Biol Ther. 2013; 13 (9): 1315-23", text(bevacizumab, ".source")
    assert_equal "Curr Opin Rheumatol. 2012; 24 (1): 97-102", text(myelodysplasia, ".source")
    assert_equal "2012", myelodysplasia.parent.previous_element.text.strip
    [bevacizumab, myelodysplasia].each { |entry| assert entry.at("a"), text(entry, ".reference-title") }
  end

  def test_page_ranges_run_forwards
    backwards = content_pages.fetch("publications.html").css(".source").map { |source| source.text.split.join(" ") }.select { |source| backwards?(source) }

    assert_empty backwards
  end

  private

  def publication(title)
    content_pages.fetch("publications.html").css(".reference-list > li").find { |entry| text(entry, ".reference-title").start_with?(title) } || flunk("Missing: #{title}")
  end

  # The last page may be shortened: 830-4 means 830-834.
  def backwards?(source)
    first, last = source[/: *(\d+ *[-–] *\d+)\z/, 1]&.split(/ *[-–] */)
    return false unless first

    (first[0...-last.size].to_s + last).to_i < first.to_i
  end
end
