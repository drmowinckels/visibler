describe("detect_change_points()", {
  it("returns a tidy data frame on real data", {
    out <- detect_change_points(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("tracker", "odate", "value"))
  })

  it("returns an empty frame when no requested trackers are present", {
    out <- detect_change_points(
      load_sample_visible(),
      trackers = "tracker-that-does-not-exist"
    )
    expect_equal(nrow(out), 0L)
  })

  it("respects max_breaks", {
    out <- detect_change_points(load_sample_visible(), max_breaks = 1L)
    skip_if(nrow(out) == 0L, "no change points detected on sample data")
    counts <- table(out$tracker)
    expect_true(all(counts <= 1L))
  })
})
