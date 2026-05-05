describe("recovery_trajectory()", {
  it("returns a tidy data frame with mean_z per lag and tracker", {
    v <- load_sample_visible()
    m <- load_sample_matrix()
    out <- recovery_trajectory(v, m)
    expect_s3_class(out, "data.frame")
    expect_named(out, c("tracker", "days_after", "mean_z", "se", "n"))
  })

  it("auto-builds the matrix when mat is NULL", {
    out <- recovery_trajectory(load_sample_visible())
    expect_s3_class(out, "data.frame")
  })

  it("returns empty when matrix has fewer than five columns", {
    m <- load_sample_matrix()[, 1:3, drop = FALSE]
    out <- recovery_trajectory(load_sample_visible(), m)
    expect_equal(nrow(out), 0L)
  })

  it("inverts the requested trackers", {
    v <- load_sample_visible()
    m <- load_sample_matrix()
    flipped <- recovery_trajectory(v, m, invert_trackers = "Resting HR")
    plain <- recovery_trajectory(v, m, invert_trackers = character(0))
    rh_flipped <- flipped$mean_z[flipped$tracker == "Resting HR"]
    rh_plain <- plain$mean_z[plain$tracker == "Resting HR"]
    skip_if(
      length(rh_flipped) == 0L || length(rh_plain) == 0L,
      "fixture produced no Resting HR recovery rows"
    )
    expect_equal(rh_flipped, -rh_plain)
  })
})
