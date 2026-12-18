HTMLWidgets.widget({
  name: 'diffr2',
  type: 'output',

  factory: function(el, width, height) {

    return {
      renderValue: function(x) {
        document.body.style.overflow = "auto";

        // only for standalone widgets, do not restyle documents or apps
        if (document.getElementById("htmlwidget_container") && x.colorScheme !== "light") {
          var style = document.createElement("style");
          var css = "body { background-color: #0d1117 !important; }";
          style.textContent = x.colorScheme === "dark" ? css : "@media (prefers-color-scheme: dark) { " + css + " }";
          document.head.appendChild(style);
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

        // FIXME not required?
        // diff2htmlUi.highlightCode();
      },

      // empty
      resize: function(width, height) {}

    };
  }
});
