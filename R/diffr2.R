
#' create a diff as character string
#' @description creates a diff of two text files. Based on jsdiff (BSD)
#' javascript library by Kevin Decker. If character vectors are supplied, a
#' diff will be created from them as well.
#'
#' @examples
#'  create_diff("foo\nbar", "foo\nbaz")
#'
#' @param oldFile old
#' @param newFile new
#' @importFrom V8 v8
#' @export
create_diff <- function(oldFile = NULL, newFile = NULL) {

  if (is.null(oldFile) || is.null(newFile)) {
    stop("oldFile and/or newFile not found")
  }

  # R 4.1 on Windows errors if the string cannot be converted to a file name
  are_files <- length(oldFile) == 1 && length(newFile) == 1 &&
    isTRUE(tryCatch(suppressWarnings(file.exists(oldFile) && file.exists(newFile)), error = function(e) FALSE))

  if (are_files) {
    old_bytes <- readBin(oldFile, what = "raw", n = file.size(oldFile))
    new_bytes <- readBin(newFile, what = "raw", n = file.size(newFile))
    oldFile <- basename(oldFile)
    newFile <- basename(newFile)

    if (any(old_bytes == as.raw(0L)) || any(new_bytes == as.raw(0L))) {
      if (identical(old_bytes, new_bytes)) return("")
      return(sprintf("diff --git %s %s\nBinary files %s and %s differ\n", oldFile, newFile, oldFile, newFile))
    }

    texts <- c(rawToChar(old_bytes), rawToChar(new_bytes))
    utf8 <- validUTF8(texts)
    Encoding(texts)[utf8] <- "UTF-8"
    cp1252 <- iconv(texts[!utf8], from = "CP1252", to = "UTF-8")
    cp1252[is.na(cp1252)] <- iconv(texts[!utf8][is.na(cp1252)], from = "latin1", to = "UTF-8")
    texts[!utf8] <- cp1252
    texts <- gsub("\r\n", "\n", texts, fixed = TRUE)
    old <- texts[1]
    new <- texts[2]
  } else {
    old <- paste(enc2utf8(oldFile), collapse = "\n")
    new <- paste(enc2utf8(newFile), collapse = "\n")
    oldFile <- "file"
    newFile <- "file"
  }

  ct <- V8::v8()
  ct$source(system.file("js/jsdiff-10.0.1/diff.min.js", package = "diffr2"))

  z <- ct$call("function(oldFile, newFile, oldText, newText) {return Diff.createTwoFilesPatch(oldFile, newFile, oldText, newText);}",
               oldFile, newFile, old, new)
  z
}

#' @title View text file differences
#' @description Shows diff based on the diff2html (MIT) js library by Rodrigo Fernandes. Most of the option descriptions are from their github page.
#' @param oldFile Your reference file (the old file). Either a path or a character.
#' @param newFile Your comparison file (the new file). Either a path or a character.
#' @param diff Alternatively you can provide your diff file. Either a path or a character. If provided, it overrides oldFile & newFile diff.
#' @param width for \code{\link{createWidget}}
#' @param height for \code{\link{createWidget}}
#' @param synchronisedScroll scroll both panes in side-by-side mode: TRUE or FALSE, default is TRUE
#' @param stickyFileHeaders make file headers sticky: TRUE or FALSE, default is TRUE
#' @param highlight syntax highlight the code on the diff: TRUE or FALSE, default is TRUE
#' @param fileListToggle allow the file summary list to be toggled: TRUE or FALSE, default is TRUE
#' @param fileListStartVisible choose if the file summary list starts visible: TRUE or FALSE, default is FALSE
#' @param fileContentToggle allow each file contents to be toggled: TRUE or FALSE, default is TRUE
#' @param outputFormat the format of the output data: 'line-by-line' or 'side-by-side', default is 'line-by-line'
#' @param drawFileList show a file list before the diff: TRUE or FALSE, default is TRUE
#' @param diffMaxChanges number of changed lines after which a file diff is deemed as too big and not displayed, default is undefined
#' @param diffMaxLineLength number of characters in a diff line after which a file diff is deemed as too big and not displayed, default is undefined
#' @param matching matching level: 'lines' for matching lines, 'words' for matching lines and words or 'none', default is none
#' @param matchWordsThreshold similarity threshold for word matching, default is 0.25
#' @param maxLineLengthHighlight only perform diff changes highlight if lines are smaller than this, default is 10000
#' @param diffStyle show differences level in each line: 'word' or 'char', default is 'word'
#' @param renderNothingWhenEmpty render nothing if the diff shows no change in its comparison: TRUE or FALSE, default is FALSE
#' @param matchingMaxComparisons perform at most this much comparisons for line matching a block of changes, default is 2500
#' @param maxLineSizeInBlockForComparison maximum number os characters of the bigger line in a block to apply comparison, default is 200
#' @param divname the default is `'htmlwidget_container'`, for shiny it must match the `output$divname`
#' @param colorScheme color scheme to use for the diff, default is 'rstudio'. Possible values are light, dark, auto which will use the browser's preferred color scheme, and rstudio, the default, which uses the editor theme of the running RStudio session, its light or dark mode and its background and foreground colors. It requires the rstudioapi package and falls back to auto outside of RStudio, and while knitting, so that saved and shared widgets do not carry the colors of the current session.
#' @param colorSchemeSwitch show a button to switch between light and dark mode: TRUE or FALSE, default is TRUE
#' @importFrom htmlwidgets createWidget
#' @export
#' @examples
#' library(diffr2)
#' file1 = tempfile()
#' writeLines("hello, world!\n", con = file1)
#' file2 = tempfile()
#' writeLines(paste0(
#' "hello world?\nI don't get it\n",
#' paste0(sample(letters, 65, replace = TRUE), collapse = "")), con = file2)
#' diffr2(file1, file2)
diffr2 <- function(
    oldFile = NULL,
    newFile = NULL,
    diff = NULL,
    width = NULL,
    height = NULL,
    synchronisedScroll = TRUE,
    stickyFileHeaders = TRUE,
    highlight = TRUE,
    fileListToggle = TRUE,
    fileListStartVisible = FALSE,
    fileContentToggle = TRUE,
    outputFormat = "line-by-line",
    drawFileList = TRUE,
    diffMaxChanges = NA,
    diffMaxLineLength = NA,
    matching = "none",
    matchWordsThreshold = 0.25,
    maxLineLengthHighlight = 10000,
    diffStyle = "word",
    renderNothingWhenEmpty = FALSE,
    matchingMaxComparisons = 2500,
    maxLineSizeInBlockForComparison = 200,
    divname = "htmlwidget_container",
    colorScheme = "rstudio",
    colorSchemeSwitch = TRUE
) {

  if (is.null(oldFile) && is.null(newFile) && is.null(diff))
    stop("no input provided")

  if (is.null(newFile) && is.null(diff))
    diff <- oldFile # override for lazy programmer

  # override if diff is provided (could be from git diff etc.)
  if (!is.null(diff)) {
    # support reading diff from file
    if (length(diff) == 1 && isTRUE(tryCatch(suppressWarnings(file.exists(diff)), error = function(e) FALSE))) {
      bytes <- readBin(diff, what = "raw", n = file.size(diff))
      diff <- rawToChar(bytes)
      if (validUTF8(diff)) {
        Encoding(diff) <- "UTF-8"
      } else {
        diff <- iconv(diff, from = "latin1", to = "UTF-8")
      }
    }
  } else {
    diff <- create_diff(oldFile, newFile)
  }

  theme <- NULL
  if (identical(colorScheme, "rstudio")) {
    if (!isTRUE(getOption("knitr.in.progress")) && requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable("1.2.1255")) {
      info <- rstudioapi::getThemeInfo()
      bg <- as.integer(regmatches(info$background, gregexpr("[0-9]+", info$background))[[1]][1:3])
      fg <- as.integer(regmatches(info$foreground, gregexpr("[0-9]+", info$foreground))[[1]][1:3])
      if (!anyNA(bg) && !anyNA(fg)) {
        # file header, border, line border and dim text: the background mixed with the foreground
        mixed <- round(bg + outer(fg - bg, c(0.06, 0.2, 0.1, 0.5)))
        theme <- list(
          scheme = if (isTRUE(info$dark)) "dark" else "light",
          bg = sprintf("#%02x%02x%02x", bg[1], bg[2], bg[3]),
          color = sprintf("#%02x%02x%02x", fg[1], fg[2], fg[3]),
          header = sprintf("#%02x%02x%02x", mixed[1, 1], mixed[2, 1], mixed[3, 1]),
          border = sprintf("#%02x%02x%02x", mixed[1, 2], mixed[2, 2], mixed[3, 2]),
          line = sprintf("#%02x%02x%02x", mixed[1, 3], mixed[2, 3], mixed[3, 3]),
          dim = sprintf("#%02x%02x%02x", mixed[1, 4], mixed[2, 4], mixed[3, 4])
        )
      }
    }
    colorScheme <- if (is.null(theme)) "auto" else theme$scheme
  }

  # forward options using x
  x <- list(
    diffString = diff,
    synchronisedScroll = synchronisedScroll,
    stickyFileHeaders = stickyFileHeaders,
    highlight = highlight,
    fileListToggle = fileListToggle,
    fileListStartVisible = fileListStartVisible,
    fileContentToggle = fileContentToggle,
    outputFormat = outputFormat,
    drawFileList = drawFileList,
    diffMaxChanges = diffMaxChanges,
    diffMaxLineLength = diffMaxLineLength,
    matching = matching,
    matchWordsThreshold = matchWordsThreshold,
    maxLineLengthHighlight = maxLineLengthHighlight,
    diffStyle = diffStyle,
    renderNothingWhenEmpty = renderNothingWhenEmpty,
    matchingMaxComparisons = as.character(matchingMaxComparisons),
    maxLineSizeInBlockForComparison = as.character(maxLineSizeInBlockForComparison),
    divname = divname,
    colorScheme = as.character(colorScheme),
    colorSchemeSwitch = colorSchemeSwitch,
    theme = theme,
    highlightCss = paste(
      readLines(system.file("htmlwidgets/lib/highlight.js-11.12.0/github.min.css", package = "diffr2"), warn = FALSE),
      collapse = "\n"
    )
  )

  # create the widget
  createWidget(
    name = "diffr2",
    x = x,
    width = width,
    height = height,
    package = "diffr2"
  )
}

#' Wrapper functions for using \pkg{diffr2} in \pkg{shiny}
#'
#' Use \code{diffr2Output()} to create a UI element, and \code{renderDiffr2()}
#' to render the diffr2 widget.
#' @inheritParams htmlwidgets::shinyWidgetOutput
#' @param width,height the width and height of the diffr2 widget
#' @rdname diffr2-shiny
#' @export
diffr2Output <- function(outputId, width = "100%", height = "400px") {
  htmlwidgets::shinyWidgetOutput(outputId, "diffr2", width, height, "diffr2")
}
# use expr description from htmlwidgets to avoid bad inherit params code
#' @details When calling \code{renderDiffr2()} make sure that \code{divname}
#' matches the selected shiny output name. The div name is used to attach the
#' diff2html output. Otherwise the canvas will be blank.
#' @param expr An expression that generates an HTML widget (or a
#'   \href{https://rstudio.github.io/promises/}{promise} of an HTML widget).
#' @rdname diffr2-shiny
#' @export
renderDiffr2 <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) expr <- substitute(expr) # force quoted
  htmlwidgets::shinyRenderWidget(expr, diffr2Output, env, quoted = TRUE)
}
