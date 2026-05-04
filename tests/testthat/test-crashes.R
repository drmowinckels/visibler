describe("crash_episodes()", {
  it("returns one row per consecutive crash run", {
    out <- crash_episodes(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("start", "length", "severity"))
    expect_s3_class(out$start, "Date")
    expect_s3_class(out$severity, "factor")
  })

  it("classifies severity by run length", {
    out <- crash_episodes(load_sample_visible())
    by_severity <- split(out, out$severity)
    if (nrow(by_severity[["Mild"]]) > 0L) {
      expect_true(all(by_severity[["Mild"]]$length == 1L))
    }
    if (nrow(by_severity[["Moderate"]]) > 0L) {
      mod <- by_severity[["Moderate"]]$length
      expect_true(all(mod >= 2L & mod <= 3L))
    }
    if (nrow(by_severity[["Severe"]]) > 0L) {
      expect_true(all(by_severity[["Severe"]]$length >= 4L))
    }
  })

  it("returns empty when no Crash tracker is present", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:5),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 3
    )
    v <- prepare_visible(raw)
    out <- crash_episodes(v)
    expect_equal(nrow(out), 0L)
    expect_s3_class(out$severity, "factor")
  })
})
