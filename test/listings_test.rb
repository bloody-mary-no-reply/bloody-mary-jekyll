require_relative "test_helper"
require_relative "browser_helper"
require_relative "articles_helper"
require "yaml"

# T-019: the CV and the lists of publications, announcements and presentations.
class ListingsTest < Minitest::Test
  include SiteHelper
  include BrowserHelper
  include ArticlesHelper

  UNDATED = "Χωρίς έτος"
  # Page => sections in order, each with its data file and the folder holding its PDFs.
  LISTINGS = {
    "publications.html" => {
      "Δημοσιεύσεις σε διεθνή περιοδικά" => ["international_publications", ""],
      "Δημοσιεύσεις σε ελληνικά περιοδικά" => ["greek_publications", ""]
    },
    "announcements.html" => {
      "Διεθνή συνέδρια" => ["international_announcements", "announcements/"],
      "Ελληνικά συνέδρια" => ["greek_announcements", "announcements/"]
    },
    "presentations.html" => {
      "Ομιλίες" => ["talks", "talks/"],
      "Ανασκοπήσεις" => ["reviews", "reviews/"],
      "Βιβλιογραφικές ενημερώσεις" => ["bibliographies", "bibliographies/"],
      "Παρουσιάσεις περιστατικών" => ["case_reports", "case-reports/"]
    }
  }.freeze
  CV_KEPT = [
    "Σπούδασα στην Ιατρική Σχολή Κρήτης", "Κατά τη διάρκεια της ειδικότητάς μου", "Είμαι μέλος του Ιατρικού Συλλόγου Αθηνών",
    "Έχω πλούσιο ερευνητικό έργο", "Το Μάρτιο του 2016 απέκτησα τον τίτλο του διδάκτορα", "Ήμουν υπότροφος της Ελληνικής Αιματολογικής Εταιρείας"
  ].freeze
  CV_NEW = [
    "Από το Δεκέμβριο του 2016 έως το 2022 εργάστηκα στο Ωνάσειο Καρδιοχειρουργικό Κέντρο ως Επιμελήτρια Β' Αιματολόγος " \
    "στο ενιαίο τμήμα Κλινικής Αιματολογίας - Αιμοδοσίας - Πήξης / Αιμόστασης.",
    "Από το 2022 έως το 2024 παρακολούθησα μεταπτυχιακή εκπαίδευση στην Κλινική και Εργαστηριακή Γενετική " \
    "στο Εθνικό και Καποδιστριακό Πανεπιστήμιο Αθηνών.",
    "Από το 2023 είμαι Επιμελήτρια Α' Αιματολόγος στο ίδιο τμήμα, στο Ωνάσειο Νοσοκομείο."
  ].freeze

  def test_pages_use_the_new_layout_without_tables
    ["cv.html", *LISTINGS.keys].each do |path|
      page = parse(site_file(path))

      assert page.at('link[href="/assets/css/site.css"]'), path
      assert_empty page.css("table, .owl-carousel"), path
    end
  end

  def test_sections_list_every_entry_once
    each_listing do |name, section, data, _|
      assert_equal data.map { |entry| plain(entry["title"]) }.sort, items(section).map { |item| text(item, ".reference-title") }.sort, name
    end
  end

  def test_entries_are_grouped_by_year_newest_first_and_undated_last
    each_listing do |name, section, data, _|
      years = data.map { |entry| year(entry) }.uniq.sort_by { |year| year == UNDATED ? 1 : -year.to_i }
      assert_equal years, section.css("h3").map { |heading| heading.text.strip }, name

      section.css("h3").each do |heading|
        expected = data.select { |entry| year(entry) == heading.text.strip }.map { |entry| plain(entry["title"]) }
        assert_equal expected, heading.next_element.css("> li .reference-title").map { |title| plain(title.inner_html) }, "#{name} #{heading.text}"
      end
    end
  end

  def test_entries_keep_their_authors_and_source_details
    each_listing do |name, section, data, _|
      data.each do |entry|
        item = item_for(section, entry)
        details = entry.values_at("magazine", "year", "issue", "volume", "page_range").compact.map { |value| plain(value) }

        assert_equal plain(entry["authors"]), text(item, ".authors"), name
        assert_equal entry["authors"].scan(/<b>/).size, item.css(".authors b").size, "#{name}: #{entry["title"]}"
        details.each { |detail| assert_includes text(item, ".source"), detail, "#{name}: #{entry["title"]}" }
      end
    end
  end

  def test_entries_with_a_file_offer_it_as_a_pdf
    each_listing do |name, section, data, folder|
      data.each do |entry|
        file = entry["pfile_file_name"]
        link = item_for(section, entry).at("a")

        assert_equal file && "Λήψη (PDF)", link&.text&.strip, "#{name}: #{entry["title"]}"
        assert_equal "/assets/publications/#{folder}#{file}", decode(link["href"].gsub("+", "%2B")) if file
      end
    end
  end

  def test_cv_keeps_its_text_and_gives_the_current_post
    page = parse(site_file("cv.html"))
    content = page.at("main").text.split.join(" ")

    assert_equal "Θεώνη Κανελλοπούλου", text(page, "main h1")
    assert_equal "Θεώνη Κανελλοπούλου", page.at("main img")&.[]("alt")
    [*CV_KEPT, *CV_NEW].each { |passage| assert_includes content, passage }
    refute_includes content, "εργάζομαι στο Ωνάσειο Καρδιοχειρουργικό Κέντρο"
  end

  def test_pages_fit_on_a_phone
    ["cv.html", *LISTINGS.keys].each do |path|
      page = visit(path, viewport: PHONE)

      assert_operator page.evaluate("document.documentElement.scrollWidth"), :<=, PHONE[:width], path
    end
  end

  private

  def each_listing
    LISTINGS.each do |path, sections|
      nodes = parse(site_file(path)).css("main section")
      assert_equal sections.keys, nodes.map { |node| text(node, "h2") }, path
      sections.zip(nodes).each { |(name, (file, folder)), node| yield name, node, YAML.load_file(File.join(ROOT, "_data/#{file}.yml")), folder }
    end
  end

  def items(section)
    section.css(".reference-list > li")
  end

  def item_for(section, entry)
    items(section).find { |item| text(item, ".reference-title") == plain(entry["title"]) } || flunk("Missing: #{entry["title"]}")
  end

  # Some entries carry the year in the issue field, some inside a longer date and some not at all.
  def year(entry)
    entry.values_at("year", "issue").filter_map { |value| value.to_s[/(?:19|20)\d\d/] }.first || UNDATED
  end

  def plain(html)
    Nokogiri::HTML.fragment(html.to_s).text.split.join(" ")
  end
end
