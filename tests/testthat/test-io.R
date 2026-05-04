describe("read_visible()", {
  it("reads from a path", {
    tmp <- withr::local_tempfile(fileext = ".csv")
    writeLines(tiny_csv_text(), tmp)
    raw <- read_visible(tmp)
    expect_s3_class(raw, "data.frame")
    expect_true(all(
      c(
        "observation_date",
        "tracker_name",
        "tracker_category",
        "observation_value"
      ) %in%
        names(raw)
    ))
    expect_equal(nrow(raw), 5L)
  })

  it("reads from a text scalar", {
    raw <- read_visible(text = tiny_csv_text())
    expect_equal(nrow(raw), 5L)
    expect_equal(sum(raw$tracker_name == "Note"), 1L)
  })

  it("trims whitespace from header names", {
    txt <- paste0(
      "observation_date , tracker_name , tracker_category , observation_value\n",
      "2024-01-01,Stability Score,Symptoms,3"
    )
    raw <- read_visible(text = txt)
    expect_true("observation_date" %in% names(raw))
  })

  it("errors when no input is supplied", {
    expect_error(read_visible(), "Supply either")
  })

  it("errors when both inputs are supplied", {
    tmp <- withr::local_tempfile(fileext = ".csv")
    writeLines(tiny_csv_text(), tmp)
    expect_error(
      read_visible(path = tmp, text = tiny_csv_text()),
      "only one of"
    )
  })

  it("errors on a missing file", {
    expect_error(read_visible("does-not-exist.csv"), "File not found")
  })

  it("errors when required columns are missing", {
    bad <- "foo,bar\n1,2"
    expect_error(read_visible(text = bad), "missing column")
  })

  it("errors on non-character text", {
    expect_error(read_visible(text = 123), "length-one character")
  })
})
