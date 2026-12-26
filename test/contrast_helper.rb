# Measures colour contrast in the browser, as WCAG AA defines it. Needs BrowserHelper.
module ContrastHelper
  TEXT_CONTRAST = 4.5
  CONTROL_CONTRAST = 3.0

  # Finds the background an element is really seen against, then compares colours as WCAG defines.
  CONTRAST_JS = <<~JS.freeze
    const rgba = (colour) => colour.match(/[\\d.]+/g).map(Number);
    const isClear = (colour) => rgba(colour)[3] === 0;
    const background = (element) => {
      for (let node = element; node; node = node.parentElement) {
        const colour = getComputedStyle(node).backgroundColor;
        if (!isClear(colour)) return colour;
      }
      return "rgb(255, 255, 255)";
    };
    const luminance = (colour) => rgba(colour).slice(0, 3)
      .map((value) => value / 255)
      .map((value) => value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4)
      .reduce((sum, value, index) => sum + value * [0.2126, 0.7152, 0.0722][index], 0);
    const contrast = (one, other) => {
      const [light, dark] = [luminance(one), luminance(other)].sort((a, b) => b - a);
      return (light + 0.05) / (dark + 0.05);
    };
  JS

  def run_in(page, body)
    page.evaluate("(() => { #{CONTRAST_JS} #{body} })()")
  end

  def low_contrast_text(page)
    run_in(page, <<~JS)
      return [...document.body.querySelectorAll("*")]
        .filter((element) => element.checkVisibility() && [...element.childNodes].some((node) => node.nodeType === 3 && node.data.trim()))
        .map((element) => [element.textContent.trim().slice(0, 40), contrast(getComputedStyle(element).color, background(element))])
        .filter(([, ratio]) => ratio < #{TEXT_CONTRAST})
        .map(([text, ratio]) => `${text}: ${ratio.toFixed(1)}`);
    JS
  end
end
