require "ferrum"
require "webrick"

# Opens pages of the built site in headless Chrome. One server and one browser serve the whole run.
module BrowserHelper
  PHONE = { width: 360, height: 740 }.freeze
  DESKTOP = { width: 1200, height: 800 }.freeze

  def self.server
    @server ||= WEBrick::HTTPServer.new(
      Port: 0, BindAddress: "127.0.0.1", DocumentRoot: SiteHelper::SITE, AccessLog: [], Logger: WEBrick::Log.new(File::NULL)
    ).tap { |server| Thread.new { server.start } }
  end

  def self.browser
    @browser ||= Ferrum::Browser.new(browser_options: ENV["CI"] ? { "no-sandbox" => nil } : {}, process_timeout: 30)
  end

  def self.stop
    @browser&.quit
    @server&.shutdown
  end

  Minitest.after_run { stop }

  def visit(path, viewport:, javascript: true)
    page = BrowserHelper.browser.create_page
    page.set_viewport(**viewport)
    page.command("Emulation.setScriptExecutionDisabled", value: !javascript)
    page.go_to("http://127.0.0.1:#{BrowserHelper.server.config[:Port]}/#{path}")
    page
  end

  # Chrome clicks at a position on screen, so the node has to be in view first.
  def scroll_to(node)
    node.tap { node.evaluate("this.scrollIntoView({ block: 'center' })") }
  end

  def visible?(node)
    node.evaluate("this.checkVisibility({ visibilityProperty: true })")
  end
end
