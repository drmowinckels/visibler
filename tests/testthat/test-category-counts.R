describe("category_counts()", {
  it("returns one row per category sorted descending", {
    out <- category_counts(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("category", "n"))
    expect_true(all(diff(out$n) <= 0))
  })

  it("excludes Funcap categories by default", {
    out <- category_counts(load_sample_visible())
    expect_false(any(grepl("^Funcap", out$category)))
  })

  it("retains Funcap when asked", {
    out <- category_counts(load_sample_visible(), exclude_funcap = FALSE)
    expect_true(any(grepl("^Funcap", out$category)))
  })

  it("requires a <visible> object", {
    expect_error(category_counts(list()), "<visible>")
  })
})
