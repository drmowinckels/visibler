describe("anomaly_days()", {
  it("returns a tidy frame with the expected columns", {
    out <- anomaly_days(load_sample_matrix())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("odate", "n_spikes", "n_logged", "flag"))
    expect_type(out$flag, "logical")
  })

  it("attaches z-scores as the 'z' attribute", {
    out <- anomaly_days(load_sample_matrix())
    expect_true(is.matrix(attr(out, "z")))
    expect_equal(ncol(attr(out, "z")), ncol(load_sample_matrix()))
  })

  it("respects min_spikes when supplied", {
    loose <- anomaly_days(load_sample_matrix(), min_spikes = 1L)
    strict <- anomaly_days(load_sample_matrix(), min_spikes = 100L)
    expect_gte(sum(loose$flag), sum(strict$flag))
  })

  it("returns empty for a 0-column matrix", {
    out <- anomaly_days(matrix(numeric(), nrow = 0L, ncol = 0L))
    expect_equal(nrow(out), 0L)
  })
})
