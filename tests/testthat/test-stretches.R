describe("stability_stretches()", {
  it("returns best/worst on real data", {
    out <- stability_stretches(load_sample_visible())
    expect_named(out, c("best", "worst", "median", "margin"))
    expect_true(is.numeric(out$median))
  })

  it("returns empty result when too few observations", {
    obs <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:4),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = c(3, 4, 3, 4, 5),
      stringsAsFactors = FALSE
    )
    v <- prepare_visible(obs)
    out <- stability_stretches(v)
    expect_null(out$best)
    expect_null(out$worst)
    expect_true(is.na(out$median))
  })

  it("detects an obvious dip", {
    n <- 60L
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:(n - 1L)),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = c(rep(4, 20), rep(2, 20), rep(4, 20)),
      stringsAsFactors = FALSE
    )
    v <- prepare_visible(raw)
    out <- stability_stretches(v)
    expect_false(is.null(out$worst))
    expect_gte(out$worst$length, 10L)
  })
})
