describe("prepare_visible()", {
  it("returns a <visible> object with expected structure", {
    v <- load_sample_visible()
    expect_s3_class(v, "visible")
    expect_named(
      v,
      c(
        "observations",
        "notes",
        "span_days",
        "is_multi_year",
        "recent_cutoff",
        "recent_label",
        "recent"
      )
    )
    expect_s3_class(v$observations$odate, "Date")
    expect_type(v$observations$value, "double")
  })

  it("renames HRV to HR Variability", {
    v <- prepare_visible(read_visible(text = tiny_csv_text()))
    expect_true("HR Variability" %in% v$observations$tracker)
    expect_false("HRV" %in% v$observations$tracker)
  })

  it("separates Note rows into the notes table", {
    v <- prepare_visible(read_visible(text = tiny_csv_text()))
    expect_equal(nrow(v$notes), 1L)
    expect_equal(v$notes$note, "Tired today")
    expect_false("Note" %in% v$observations$tracker)
  })

  it("orders notes most recent first", {
    txt <- paste(
      "observation_date,tracker_name,tracker_category,observation_value",
      "2024-01-01,Note,Note,old",
      "2024-02-01,Note,Note,newer",
      "2024-03-01,Note,Note,newest",
      sep = "\n"
    )
    v <- prepare_visible(read_visible(text = txt))
    expect_equal(v$notes$note, c("newest", "newer", "old"))
  })

  it("flags single-year datasets", {
    v <- prepare_visible(read_visible(text = singleyear_csv_text()))
    expect_false(v$is_multi_year)
    expect_equal(v$recent_label, "all your data")
  })

  it("uses a 12-month recent window for multi-year data", {
    v <- load_sample_visible()
    expect_true(v$is_multi_year)
    expect_equal(v$recent_label, "your last 12 months")
    expect_equal(v$recent_cutoff, max(v$observations$odate) - 365L)
    expect_lte(max(v$recent$odate) - min(v$recent$odate), 365)
  })

  it("accepts a path or text directly", {
    tmp <- withr::local_tempfile(fileext = ".csv")
    writeLines(tiny_csv_text(), tmp)
    v_path <- prepare_visible(tmp)
    expect_s3_class(v_path, "visible")

    v_text <- prepare_visible(tiny_csv_text())
    expect_s3_class(v_text, "visible")
  })

  it("errors on raw input that lacks required columns", {
    expect_error(prepare_visible(data.frame(a = 1)), "missing column")
  })
})

describe("print.visible()", {
  it("prints a multi-line summary", {
    v <- load_sample_visible()
    expect_snapshot(print(v))
  })
})
