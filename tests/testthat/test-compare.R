describe("compare_trackers()", {
  it("returns scaled, paired and ccf data", {
    cmp <- compare_trackers(
      load_sample_visible(),
      "HR Variability",
      "Stability Score"
    )
    expect_named(cmp, c("scaled", "paired", "r", "n_paired", "ccf", "best_lag"))
    expect_s3_class(cmp$ccf, "data.frame")
    expect_named(cmp$ccf, c("lag", "r"))
    expect_true(is.numeric(cmp$r))
  })

  it("returns NA r when too few paired days exist", {
    cmp <- compare_trackers(
      load_sample_visible(),
      "HR Variability",
      "Stability Score",
      min_pairs = 1e6
    )
    expect_true(is.na(cmp$r))
    expect_null(cmp$best_lag)
  })

  it("errors when given identical tracker names", {
    expect_error(
      compare_trackers(
        load_sample_visible(),
        "HR Variability",
        "HR Variability"
      ),
      "different trackers"
    )
  })

  it("errors when one tracker has no observations", {
    expect_error(
      compare_trackers(
        load_sample_visible(),
        "tracker-does-not-exist",
        "Stability Score"
      ),
      "No observations"
    )
  })
})
