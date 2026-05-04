describe("exertion_trackers()", {
  it("returns the four standard demand tags", {
    expect_length(exertion_trackers(), 4L)
    expect_true(all(
      c(
        "Physically active",
        "Mentally demanding",
        "Socially demanding",
        "Emotionally stressful"
      ) %in%
        exertion_trackers()
    ))
  })
})

describe("pem_lag_correlations()", {
  it("returns one row per tracker x lag combination with enough data", {
    out <- pem_lag_correlations(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("tracker", "lag", "r", "n"))
    expect_true(all(out$n >= 15L))
  })

  it("respects min_pairs", {
    strict <- pem_lag_correlations(load_sample_visible(), min_pairs = 1000L)
    expect_equal(nrow(strict), 0L)
  })

  it("returns empty when no demand trackers are present", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:30),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 3
    )
    v <- prepare_visible(raw)
    out <- pem_lag_correlations(v)
    expect_equal(nrow(out), 0L)
  })
})

describe("exertion_envelope()", {
  it("returns one row per non-empty bin", {
    out <- exertion_envelope(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("ex_bin", "n", "mean_stab", "se"))
    expect_true(all(out$n >= 3L))
  })

  it("preserves bin labels as a factor", {
    out <- exertion_envelope(load_sample_visible())
    expect_s3_class(out$ex_bin, "factor")
  })
})

describe("pacing_score()", {
  it("returns a long data frame with a pacing column", {
    out <- pacing_score(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_true("pacing" %in% names(out))
  })

  it("returns empty when fewer than two demand trackers exist", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:30),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 3
    )
    v <- prepare_visible(raw)
    out <- pacing_score(v)
    expect_equal(nrow(out), 0L)
  })

  it("k controls how quickly load_k starts populating", {
    out_short <- pacing_score(load_sample_visible(), k = 5L, min_k = 2L)
    out_long <- pacing_score(load_sample_visible(), k = 21L, min_k = 2L)
    first_short <- which(!is.na(out_short$load_k))[1L]
    first_long <- which(!is.na(out_long$load_k))[1L]
    expect_lte(first_short, first_long)
  })
})
