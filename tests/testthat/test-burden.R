describe("daily_burden()", {
  it("returns a tidy frame with one row per scored day", {
    out <- daily_burden(load_sample_matrix())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("odate", "burden", "n_logged"))
    expect_s3_class(out$odate, "Date")
  })

  it("respects min_logged", {
    loose <- daily_burden(load_sample_matrix(), min_logged = 1L)
    strict <- daily_burden(load_sample_matrix(), min_logged = 50L)
    expect_gte(nrow(loose), nrow(strict))
  })

  it("returns zero rows for an empty matrix", {
    out <- daily_burden(matrix(numeric(), nrow = 0L, ncol = 0L))
    expect_equal(nrow(out), 0L)
  })

  it("handles a constant column without dividing by zero", {
    m <- matrix(
      c(1, 1, 1, 2, 3, 4),
      nrow = 3,
      dimnames = list(
        c("2024-01-01", "2024-01-02", "2024-01-03"),
        c("flat", "varied")
      )
    )
    out <- daily_burden(m, min_logged = 1L)
    expect_true(all(is.finite(out$burden)))
  })
})
