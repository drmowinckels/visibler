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

describe("tracker_overlay()", {
  it("returns scaled, paired and n_paired for >=2 trackers", {
    ov <- tracker_overlay(
      load_sample_visible(),
      c("HR Variability", "Resting HR", "Stability Score")
    )
    expect_named(ov, c("scaled", "paired", "n_paired"))
    expect_named(ov$scaled, c("tracker", "odate", "value", "z"))
    expect_setequal(
      as.character(unique(ov$scaled$tracker)),
      c("HR Variability", "Resting HR", "Stability Score")
    )
    expect_true(all(
      c("HR Variability", "Resting HR", "Stability Score") %in% names(ov$paired)
    ))
    expect_equal(ov$n_paired, nrow(ov$paired))
  })

  it("preserves the requested tracker order on the scaled factor", {
    trackers <- c("Stability Score", "HR Variability", "Resting HR")
    ov <- tracker_overlay(load_sample_visible(), trackers)
    expect_equal(levels(ov$scaled$tracker), trackers)
  })

  it("only keeps complete cases in paired", {
    ov <- tracker_overlay(
      load_sample_visible(),
      c("HR Variability", "Stability Score", "Brain Fog")
    )
    expect_true(all(stats::complete.cases(
      ov$paired[, c("HR Variability", "Stability Score", "Brain Fog")]
    )))
  })

  it("errors on fewer than two trackers", {
    expect_error(
      tracker_overlay(load_sample_visible(), "Stability Score"),
      "at least two"
    )
  })

  it("errors on duplicated trackers", {
    expect_error(
      tracker_overlay(
        load_sample_visible(),
        c("Stability Score", "Stability Score")
      ),
      "unique"
    )
  })

  it("errors when a tracker is missing from the export", {
    expect_error(
      tracker_overlay(
        load_sample_visible(),
        c("Stability Score", "tracker-does-not-exist")
      ),
      "No observations"
    )
  })

  it("respects window = 'recent'", {
    v <- load_sample_visible()
    ov <- tracker_overlay(
      v,
      c("HR Variability", "Stability Score"),
      window = "recent"
    )
    expect_true(all(ov$scaled$odate >= v$recent_cutoff))
  })
})
