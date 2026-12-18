HTMLWidgets.widget({
  name: 'diffr2',
  type: 'output',

  factory: function(el, width, height) {

    return {
      renderValue: function(x) {
        document.body.style.overflow = "auto";

        // the syntax themes are stored as two media queries, scope them to the selected scheme
        if (!document.getElementById("diffr2-highlight")) {
          var style = document.createElement("style");
          style.id = "diffr2-highlight";
          style.textContent = x.highlightCss;
          document.head.appendChild(style);
          var scoped = [];
          Array.from(style.sheet.cssRules).forEach(function(media) {
            var scheme = media.media.mediaText.indexOf("dark") > -1 ? "dark" : "light";
            Array.from(media.cssRules).forEach(function(rule) {
              var selectors = rule.selectorText.split(",").map(function(s) {
                return '[data-diffr2-scheme="' + scheme + '"] ' + s.trim();
              });
              scoped.push(selectors.join(",") + "{" + rule.style.cssText + "}");
            });
          });
          // the theme background must not cover the added and removed line colors
          scoped.push('[data-diffr2-scheme] .d2h-code-line-ctn.hljs{background:transparent}');
          style.textContent = scoped.join("\n");
        }

        /*
          console.log(x);
          console.log(el);
        */

        // either needed?
        //document.addEventListener('DOMContentLoaded', function () {
        //$(funtion() {
        var targetElement = document.getElementById(x.divname) || el;
        if (targetElement === el) el.style.height = "auto";
        var configuration = {
          synchronisedScroll: x.synchronisedScroll,
          stickyFileHeaders: x.stickyFileHeaders,
          highlight: x.highlight,
          fileListToggle: x.fileListToggle,
          fileListStartVisible: x.fileListStartVisible,
          fileContentToggle: x.fileContentToggle,
          outputFormat: x.outputFormat,
          drawFileList: x.drawFileList,
          diffMaxLineLength: x.diffMaxLineLength,
          matching: x.matching,
          matchWordsThreshold: x.matchWordsThreshold,
          maxLineLengthHighlight: x.maxLineLengthHighlight,
          diffStyle: x.diffStyle,
          renderNothingWhenEmpty: x.renderNothingWhenEmpty,
          matchingMaxComparisons: x.matchingMaxComparisons,
          maxLineSizeInBlockForComparison: x.maxLineSizeInBlockForComparison,
          colorScheme: x.colorScheme,
        };
        if (x.diffMaxChanges !== null) configuration.diffMaxChanges = x.diffMaxChanges;
        var diff2htmlUi = new Diff2HtmlUI(targetElement, x.diffString, configuration);
        diff2htmlUi.draw();

        var query = window.matchMedia("(prefers-color-scheme: dark)");
        var choice = x.colorScheme;
        var button = document.createElement("button");
        button.type = "button";
        button.className = "diffr2-scheme-switch";
        button.style.cssText = "display: block; margin: 0 0 6px auto; padding: 3px 10px; font: 12px sans-serif; border: 1px solid #8886; border-radius: 6px; background: transparent; cursor: pointer;";

        var apply = function() {
          var scheme = choice === "auto" ? (query.matches ? "dark" : "light") : choice;
          targetElement.setAttribute("data-diffr2-scheme", scheme);
          ["light", "dark", "auto"].forEach(function(s) {
            targetElement.querySelectorAll(".d2h-" + s + "-color-scheme").forEach(function(node) {
              node.classList.replace("d2h-" + s + "-color-scheme", "d2h-" + scheme + "-color-scheme");
            });
          });
          // only for standalone widgets, do not restyle documents or apps
          if (document.getElementById("htmlwidget_container")) {
            document.body.style.setProperty("background-color", scheme === "dark" ? "#0d1117" : "white", "important");
          }
          button.textContent = scheme === "dark" ? "Light mode" : "Dark mode";
          button.style.color = scheme === "dark" ? "#c9d1d9" : "#24292f";
        };

        button.onclick = function() {
          choice = targetElement.getAttribute("data-diffr2-scheme") === "dark" ? "light" : "dark";
          apply();
        };
        query.addEventListener("change", apply);
        if (x.colorSchemeSwitch) targetElement.prepend(button);
        apply();

        // FIXME not required?
        // diff2htmlUi.highlightCode();
      },

      // empty
      resize: function(width, height) {}

    };
  }
});
