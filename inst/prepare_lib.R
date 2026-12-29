
# requires curl and esbuild
# Sys.setenv(PATH = paste("/opt/homebrew/bin", Sys.getenv("PATH"), sep = ":"))

# js and css files for htmlwidget

unlink("inst/htmlwidgets/lib", recursive = TRUE)
dir.create("inst/htmlwidgets/lib")

highlightjs_ver <- "11.12.0"
diff2html_ver <- "3.8.17"
jsdiff_ver <- "10.0.1"


#### highlight.js ####
highlightjs <- sprintf("inst/htmlwidgets/lib/highlight.js-%s", highlightjs_ver)
dir.create(highlightjs)

github_min_css <- tempfile()
curl::curl_download(sprintf("https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@%s/build/styles/github.min.css", highlightjs_ver), github_min_css)

github_dark_min_css <- tempfile()
curl::curl_download(sprintf("https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@%s/build/styles/github-dark.min.css", highlightjs_ver), github_dark_min_css)

writeLines(
  c(
    "@media screen and (prefers-color-scheme: light) {",
    readLines(github_min_css, warn = FALSE),
    "}",
    "@media screen and (prefers-color-scheme: dark) {",
    readLines(github_dark_min_css, warn = FALSE),
    "}"
  ),
  paste0(highlightjs, "/github.min.css")
)

hightlightjs_lic <- sprintf("https://cdn.jsdelivr.net/npm/highlight.js@%s/LICENSE", highlightjs_ver)
curl::curl_download(hightlightjs_lic, paste0(highlightjs, "/LICENSE"))


#### diff2html ####
diff2html <- sprintf("inst/htmlwidgets/lib/diff2html-%s", diff2html_ver)
dir.create(diff2html)

diff2html_min_css <- sprintf("https://cdn.jsdelivr.net/npm/diff2html@%s/bundles/css/diff2html.min.css", diff2html_ver)
curl::curl_download(diff2html_min_css, paste0(diff2html, "/diff2html.min.css"))

diff2html_ui_min_js <- sprintf("https://cdn.jsdelivr.net/npm/diff2html@%s/bundles/js/diff2html-ui.min.js", diff2html_ver)
curl::curl_download(diff2html_ui_min_js, paste0(diff2html, "/diff2html-ui.min.js"))

# older RStudio versions cannot parse the bundle as released
status <- system2("esbuild", c(
  shQuote(paste0(diff2html, "/diff2html-ui.min.js")),
  "--target=chrome69", "--minify", "--charset=utf8", "--allow-overwrite",
  shQuote(paste0("--outfile=", diff2html, "/diff2html-ui.min.js"))
))
stopifnot(status == 0)

diff2html_lic <- sprintf("https://cdn.jsdelivr.net/npm/diff2html@%s/LICENSE.md", diff2html_ver)
curl::curl_download(diff2html_lic, paste0(diff2html, "/LICENSE"))

unlink("inst/js", recursive = TRUE)
dir.create("inst/js")

#### jsdiff ####
jsdiff <- sprintf("inst/js/jsdiff-%s", jsdiff_ver)
dir.create(jsdiff)

diff_js <- sprintf("https://cdn.jsdelivr.net/npm/diff@%s/dist/diff.js", jsdiff_ver)
curl::curl_download(diff_js, paste0(jsdiff, "/diff.min.js"))

jsdiff_lic <- sprintf("https://cdn.jsdelivr.net/npm/diff@%s/LICENSE", jsdiff_ver)
curl::curl_download(jsdiff_lic, paste0(jsdiff, "/LICENSE"))

## create diffr2.yaml
diffr2_yaml <- sprintf(
"# (uncomment to add a dependency)
dependencies:
  - name: diff2html
    version: %s
    src: \"htmlwidgets/lib/diff2html-%s\"
    script:
      - diff2html-ui.min.js
    stylesheet:
      - link: diff2html.min.css",
diff2html_ver, diff2html_ver
)
writeLines(diffr2_yaml, "inst/htmlwidgets/diffr2.yaml")

## update jsdiff
r_diffr2 <- gsub(
  pattern = "js/jsdiff-[^/]+/diff.min.js",
  replacement = sprintf("js/jsdiff-%s/diff.min.js", jsdiff_ver),
  x = readLines("R/diffr2.R")
)
r_diffr2 <- gsub(
  pattern = "lib/highlight.js-[^/]+/github.min.css",
  replacement = sprintf("lib/highlight.js-%s/github.min.css", highlightjs_ver),
  x = r_diffr2
)
writeLines(r_diffr2, "R/diffr2.R")
