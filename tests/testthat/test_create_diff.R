write_bytes <- function(bytes, path) {
  writeBin(bytes, path)
  path
}

test_that("create_diff compares character input", {
  got <- create_diff("foo\nbar", "foo\nbaz")
  expect_true(startsWith(got, "Index: file\n"))
  expect_match(got, "@@ -1,2 +1,2 @@", fixed = TRUE)
  expect_match(got, "-bar", fixed = TRUE)
  expect_match(got, "+baz", fixed = TRUE)

  expect_equal(create_diff(c("a", "b"), c("a", "c")), create_diff("a\nb", "a\nc"))
})

test_that("create_diff of identical input has no hunks", {
  got <- create_diff("a", "a")
  expect_false(grepl("@@", got, fixed = TRUE))
})

test_that("create_diff requires both inputs", {
  expect_error(create_diff("a"), "not found")
  expect_error(create_diff(newFile = "a"), "not found")
  expect_error(create_diff(), "not found")
})

test_that("create_diff compares files", {
  f1 <- write_bytes(charToRaw("a\nb\n"), tempfile())
  f2 <- write_bytes(charToRaw("a\nc\n"), tempfile())
  on.exit(unlink(c(f1, f2)))

  got <- create_diff(f1, f2)
  expect_true(startsWith(got, "=====")) # files carry no Index line
  expect_match(got, paste0("--- ", basename(f1)), fixed = TRUE)
  expect_match(got, paste0("+++ ", basename(f2)), fixed = TRUE)
  expect_match(got, "-b\n+c\n", fixed = TRUE)
  expect_false(grepl("No newline", got, fixed = TRUE))
})

test_that("line endings of files are normalized", {
  f1 <- write_bytes(charToRaw("a\r\nb\r\n"), tempfile())
  f2 <- write_bytes(charToRaw("a\nc\n"), tempfile())
  on.exit(unlink(c(f1, f2)))

  got <- create_diff(f1, f2)
  expect_match(got, " a\n-b\n+c\n", fixed = TRUE)
  expect_false(grepl("\r", got, fixed = TRUE))
})

test_that("files in latin1 and utf-8 are compared as text", {
  latin1 <- write_bytes(as.raw(c(0x47, 0x72, 0xfc, 0xdf, 0x65, 0x0a)), tempfile())
  utf8 <- write_bytes(charToRaw(enc2utf8("Gr\u00fc\u00dfe\nx\n")), tempfile())
  on.exit(unlink(c(latin1, utf8)))

  got <- create_diff(latin1, utf8)
  expect_true(validUTF8(got))
  expect_equal(Encoding(got), "UTF-8")
  expect_match(got, "@@ -1,1 +1,2 @@\n Gr\u00fc\u00dfe\n+x\n", fixed = TRUE)
})

test_that("cp1252 only characters are converted", {
  cp <- write_bytes(as.raw(c(0x80, 0x0a)), tempfile())
  other <- write_bytes(charToRaw("x\n"), tempfile())
  on.exit(unlink(c(cp, other)))

  got <- create_diff(cp, other)
  expect_true(validUTF8(got))
  expect_match(got, "-\u20ac\n", fixed = TRUE)
})

test_that("binary files are reported and not diffed", {
  f1 <- write_bytes(as.raw(c(1, 0, 2)), tempfile())
  f2 <- write_bytes(as.raw(c(1, 0, 3)), tempfile())
  on.exit(unlink(c(f1, f2)))

  got <- create_diff(f1, f2)
  expect_match(got, paste0("^diff --git ", basename(f1), " ", basename(f2), "\n"))
  expect_match(got, "Binary files", fixed = TRUE)
  expect_false(grepl("@@", got, fixed = TRUE))

  expect_equal(create_diff(f1, f1), "")
  expect_match(create_diff(f1, write_bytes(charToRaw("text\n"), tempfile())), "Binary files", fixed = TRUE)
})

test_that("a character vector that is not a file is text", {
  got <- create_diff("no such file", "no such file either")
  expect_match(got, "-no such file\n", fixed = TRUE)
  expect_match(got, "+no such file either\n", fixed = TRUE)
})
