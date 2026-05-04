describe("visible_matrix()", {
  it("returns a numeric matrix with date rownames", {
    m <- load_sample_matrix()
    expect_true(is.matrix(m))
    expect_type(m, "double")
    expect_false(any(is.na(suppressWarnings(as.Date(rownames(m))))))
  })

  it("excludes Funcap categories by default", {
    m <- load_sample_matrix()
    expect_false(any(grepl("^Funcap", colnames(m))))
  })

  it("retains Funcap when asked", {
    m <- visible_matrix(load_sample_visible(), exclude_funcap = FALSE)
    expect_true(any(grepl("^Funcap", colnames(m))))
  })

  it("drops sparse columns under min_obs", {
    m_loose <- visible_matrix(load_sample_visible(), min_obs = 1L)
    m_strict <- visible_matrix(load_sample_visible(), min_obs = 1000L)
    expect_gt(ncol(m_loose), ncol(m_strict))
  })

  it("requires a <visible> object", {
    expect_error(visible_matrix(data.frame()), "<visible>")
  })
})
