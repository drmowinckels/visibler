describe("plot_tracker()", {
  it("returns a composed plot for a numeric tracker", {
    out <- plot_tracker(load_sample_visible(), "Stability Score")
    expect_s3_class(out, "patchwork")
  })

  it("handles binary trackers", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:9),
      tracker_name = "Brain fog",
      tracker_category = "Symptoms",
      observation_value = c(0, 1, 0, 1, 1, 0, 0, 1, 1, 0)
    )
    v <- prepare_visible(raw)
    out <- plot_tracker(v, "Brain fog")
    expect_s3_class(out, "patchwork")
  })
})
