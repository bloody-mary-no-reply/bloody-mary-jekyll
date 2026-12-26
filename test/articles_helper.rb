require "jekyll"
require "uri"

# The articles as Jekyll reads them, to compare with the pages it built. Needs SiteHelper.
module ArticlesHelper
  MONTHS = %w[Ιανουαρίου Φεβρουαρίου Μαρτίου Απριλίου Μαΐου Ιουνίου Ιουλίου Αυγούστου Σεπτεμβρίου Οκτωβρίου Νοεμβρίου Δεκεμβρίου].freeze

  def self.posts
    @posts ||= Jekyll::Site.new(Jekyll.configuration("source" => SiteHelper::ROOT, "destination" => SiteHelper::SITE, "quiet" => true)).tap(&:read).posts.docs
  end

  def posts
    ArticlesHelper.posts
  end

  def built_path(post)
    post.destination(SiteHelper::SITE).delete_prefix("#{SiteHelper::SITE}/")
  end

  def page_path(post)
    URI::DEFAULT_PARSER.escape(built_path(post))
  end

  def category(post)
    post.data["categories"].first
  end

  def greek_date(post)
    "#{post.date.day} #{MONTHS[post.date.month - 1]} #{post.date.year}"
  end

  def text(node, selector)
    node.at(selector)&.text.to_s.split.join(" ")
  end

  def decode(url)
    URI.decode_www_form_component(url.to_s)
  end
end
