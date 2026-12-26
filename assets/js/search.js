// Filters the articles in search.json as the visitor types. Loaded on the articles page only.
(() => {
  const search = document.querySelector(".search");
  const input = search.querySelector("input");
  const status = search.querySelector("[role=status]");
  const results = search.querySelector(".article-list");
  const categories = document.querySelector(".category-grid");
  let index;

  // "Θρόμβωσης" and "θρομβωσησ" become the same text.
  const plain = (text) => text.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().replaceAll("ς", "σ");
  const searchable = (article) => ({
    ...article,
    plainTitle: plain(article.title),
    plainText: plain([article.title, ...article.categories, article.text].join(" ")),
  });

  const download = async () => {
    const response = await fetch(search.dataset.index);
    if (!response.ok) throw new Error(`Search index: ${response.status}`);
    return (await response.json()).map(searchable);
  };

  const element = (tag, properties, ...children) => {
    const node = Object.assign(document.createElement(tag), properties);
    node.append(...children);
    return node;
  };

  const entry = ({ title, url, date, excerpt }) => element("li", {},
    element("h2", {}, element("a", { href: url }, title)),
    element("p", { className: "meta" }, date),
    element("p", { className: "excerpt" }, excerpt));

  const show = (message, articles, searching) => {
    status.textContent = message;
    results.replaceChildren(...articles.map(entry));
    categories.hidden = searching;
  };

  const count = (articles) => {
    if (articles.length === 0) return "Δεν βρέθηκαν άρθρα";
    return articles.length === 1 ? "1 άρθρο" : `${articles.length} άρθρα`;
  };

  // Articles with every word in the title come first. Both groups keep the newest first.
  const matching = (articles, words) => {
    const hasAll = (text) => words.every((word) => text.includes(word));
    const found = articles.filter(({ plainText }) => hasAll(plainText));
    const inTitle = found.filter(({ plainTitle }) => hasAll(plainTitle));
    return [...inTitle, ...found.filter((article) => !inTitle.includes(article))];
  };

  const find = async (query) => {
    const words = plain(query).split(/\s+/);
    const articles = matching(await (index ??= download()), words);
    if (query === input.value.trim()) show(count(articles), articles, true);
  };

  const fail = (error) => {
    index = undefined;
    console.error(error);
    show("Η αναζήτηση δεν είναι διαθέσιμη αυτή τη στιγμή", [], false);
  };

  const update = () => {
    const query = input.value.trim();
    return query ? find(query).catch(fail) : show("", [], false);
  };

  input.addEventListener("input", update);
})();
