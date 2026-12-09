/* Jekyll & Plaid: turn what Markdown writes into the template's and the Carnegie Mellon Web
   Kilt's components. Runs after the kit's cmu-app.js. */
(function () {
  "use strict";
  // The whole page, so it works in every layout; what a page writes as kit components already
  // is left alone
  var content = document.getElementById("main-content");
  if (!content) return;

  // Code blocks: a kit code block with a copy icon in its corner
  content.querySelectorAll("pre:not(.cmu-Snippet)").forEach(function (pre, i) {
    var code = pre.querySelector("code") || pre;
    var box = document.createElement("div");
    box.className = "cmu-Copyable";
    var block = box.appendChild(document.createElement("pre"));
    block.className = "cmu-Snippet";
    block.id = "cmu-code-" + (i + 1);
    block.appendChild(document.createElement("code")).textContent = code.textContent.replace(/\n$/, "");
    var copy = box.appendChild(document.createElement("button"));
    copy.className = "cmu-Copy";
    copy.type = "button";
    copy.setAttribute("data-cmu-copy", "#" + block.id);
    copy.setAttribute("aria-label", "Copy Code");
    copy.title = "Copy Code";
    // Markdown wraps highlighted code in two divs; replace the outermost
    (pre.closest(".highlighter-rouge") || pre).replaceWith(box);
  });

  // GitHub's callouts (> [!NOTE] and the like) become kit callouts with
  // their label; leave every other block quote as a quote, which the template styles
  var LABELS = { NOTE: "Note", TIP: "Tip", IMPORTANT: "Important", WARNING: "Warning", CAUTION: "Caution" };
  // The kit's callout colors; Note and Important stay the plain gray callout
  var COLORS = { TIP: "green", WARNING: "gold", CAUTION: "red" };
  content.querySelectorAll("blockquote").forEach(function (quote) {
    var first = quote.querySelector("p");
    var match = first && first.firstChild && first.firstChild.nodeType === 3 && first.firstChild.nodeValue.match(/^\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*/i);
    if (!match) return;
    var box = document.createElement("div");
    first.firstChild.nodeValue = first.firstChild.nodeValue.slice(match[0].length);
    if (!first.textContent.trim()) first.remove();
    var kind = match[1].toUpperCase();
    box.className = "cmu-Callout" + (COLORS[kind] ? " cmu-Callout--" + COLORS[kind] : "");
    var label = document.createElement("p");
    label.className = "cmu-label";
    label.textContent = LABELS[kind];
    box.appendChild(label);
    while (quote.firstChild) box.appendChild(quote.firstChild);
    quote.replaceWith(box);
  });

  // Tables in the template's Table__stack: give each body cell its column's heading, which
  // the template shows above the value when the table stacks on a narrow screen
  content.querySelectorAll(".Table__stack table").forEach(function (table) {
    var heads = Array.prototype.map.call(table.querySelectorAll("thead th"), function (th) {
      if (!th.hasAttribute("scope")) th.setAttribute("scope", "col");
      return th.textContent.trim();
    });
    table.querySelectorAll("tbody tr").forEach(function (row) {
      Array.prototype.forEach.call(row.children, function (cell, i) {
        if (heads[i] && !cell.hasAttribute("data-label")) cell.setAttribute("data-label", heads[i]);
      });
    });
  });
})();
