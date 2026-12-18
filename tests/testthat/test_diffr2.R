test_that("diffr2 needs input", {
  expect_error(diffr2(), "no input provided")
})

test_that("diffr2 creates a widget from texts", {
  w <- diffr2("a\nb", "a\nc")
  expect_s3_class(w, "htmlwidget")
  expect_s3_class(w, "diffr2")
  expect_match(w$x$diffString, "-b", fixed = TRUE)
  expect_match(w$x$diffString, "+c", fixed = TRUE)
})

test_that("diffr2 takes a diff as a string or from a file", {
  diff <- create_diff("a\nb", "a\nc")

  expect_equal(diffr2(diff = diff)$x$diffString, diff)
  expect_equal(diffr2(diff)$x$diffString, diff)

  f <- tempfile()
  on.exit(unlink(f))
  writeBin(charToRaw(diff), f)
  expect_equal(diffr2(diff = f)$x$diffString, diff)

  # a diff takes precedence over the files
  expect_equal(diffr2("x", "y", diff = diff)$x$diffString, diff)
})

test_that("a latin1 diff file is converted to utf-8", {
  f <- tempfile()
  on.exit(unlink(f))
  writeBin(as.raw(c(0x2d, 0x47, 0x72, 0xfc, 0xdf, 0x65, 0x0a)), f)

  got <- diffr2(diff = f)$x$diffString
  expect_true(validUTF8(got))
  expect_equal(got, "-Gr\u00fc\u00dfe\n")
})

test_that("diffr2 forwards its options", {
  w <- diffr2(
    "a", "b",
    outputFormat = "side-by-side",
    diffMaxChanges = 5,
    fileContentToggle = FALSE,
    colorScheme = "dark",
    colorSchemeSwitch = FALSE,
    matchingMaxComparisons = 10,
    divname = "mydiv"
  )
  expect_equal(w$x$outputFormat, "side-by-side")
  expect_equal(w$x$diffMaxChanges, 5)
  expect_false(w$x$fileContentToggle)
  expect_equal(w$x$colorScheme, "dark")
  expect_false(w$x$colorSchemeSwitch)
  expect_equal(w$x$matchingMaxComparisons, "10")
  expect_equal(w$x$divname, "mydiv")

  w <- diffr2("a", "b")
  expect_equal(w$x$colorScheme, "auto")
  expect_true(w$x$colorSchemeSwitch)
  expect_equal(w$x$divname, "htmlwidget_container")
  expect_true(is.na(w$x$diffMaxChanges))
})

test_that("the widget carries the highlight style", {
  css <- diffr2("a", "b")$x$highlightCss
  expect_type(css, "character")
  expect_true(nzchar(css))
})

test_that("shiny wrappers work", {
  skip_if_not_installed("shiny")

  expect_s3_class(diffr2Output("out"), "shiny.tag.list")
  expect_true(is.function(renderDiffr2(diffr2("a", "b"))))
  expect_true(is.function(renderDiffr2(quote(diffr2("a", "b")), quoted = TRUE)))
})

test_that("colorScheme rstudio uses the theme of RStudio", {
  skip_if_not_installed("rstudioapi")

  # outside of RStudio this falls back to auto
  testthat::local_mocked_bindings(isAvailable = function(...) FALSE, .package = "rstudioapi")
  w <- diffr2("a", "b", colorScheme = "rstudio")
  expect_equal(w$x$colorScheme, "auto")
  expect_null(w$x$theme)

  testthat::local_mocked_bindings(
    isAvailable = function(...) TRUE,
    getThemeInfo = function() {
      list(editor = "Test", global = "Test", dark = TRUE, foreground = "rgb(200, 200, 200)", background = "rgb(0, 0, 0)")
    },
    .package = "rstudioapi"
  )
  w <- diffr2("a", "b", colorScheme = "rstudio")
  expect_equal(w$x$colorScheme, "dark")
  expect_equal(w$x$theme$scheme, "dark")
  expect_equal(w$x$theme$bg, "#000000")
  expect_equal(w$x$theme$color, "#c8c8c8")
  expect_equal(w$x$theme$header, "#0c0c0c")
  expect_equal(w$x$theme$border, "#282828")
  expect_equal(w$x$theme$dim, "#646464")

  testthat::local_mocked_bindings(
    getThemeInfo = function() list(dark = FALSE, foreground = "rgb(0, 0, 0)", background = "rgb(255, 255, 255)"),
    .package = "rstudioapi"
  )
  expect_equal(diffr2("a", "b", colorScheme = "rstudio")$x$colorScheme, "light")
})

test_that("the rstudio color scheme is the default and not used while knitting", {
  skip_if_not_installed("rstudioapi")

  testthat::local_mocked_bindings(
    isAvailable = function(...) TRUE,
    getThemeInfo = function() list(dark = TRUE, foreground = "rgb(200, 200, 200)", background = "rgb(0, 0, 0)"),
    .package = "rstudioapi"
  )
  expect_equal(diffr2("a", "b")$x$theme$scheme, "dark")

  old_options <- options(knitr.in.progress = TRUE)
  on.exit(options(old_options), add = TRUE)
  expect_null(diffr2("a", "b")$x$theme)
  expect_equal(diffr2("a", "b")$x$colorScheme, "auto")
})
