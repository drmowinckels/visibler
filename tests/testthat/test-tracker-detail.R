describe("tracker_summary()", {
  it("returns the four named slots for a numeric tracker", {
    out <- tracker_summary(load_sample_visible(), "Stability Score")
    expect_named(out, c("trend", "dist", "weekday", "summary", "is_binary"))
    expect_false(out$is_binary)
    expect_s3_class(out$trend$odate, "Date")
    expect_s3_class(out$weekday$wday, "factor")
  })

  it("flags binary trackers", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:9),
      tracker_name = "Brain fog",
      tracker_category = "Symptoms",
      observation_value = c(0, 1, 0, 1, 1, 0, 0, 1, 1, 0)
    )
    v <- prepare_visible(raw)
    out <- tracker_summary(v, "Brain fog")
    expect_true(out$is_binary)
    expect_named(out$trend, c("week", "rate"))
    expect_named(out$dist, c("value", "n"))
  })

  it("errors on an unknown tracker", {
    expect_error(
      tracker_summary(load_sample_visible(), "tracker-does-not-exist"),
      "No observations"
    )
  })

  it("populates summary stats for numeric trackers", {
    out <- tracker_summary(load_sample_visible(), "Stability Score")
    expect_true(all(
      c("median", "q25", "q75", "min", "max", "first", "last") %in%
        names(out$summary)
    ))
    expect_true(
      out$summary$min <= out$summary$median &&
        out$summary$median <= out$summary$max
    )
  })
})
