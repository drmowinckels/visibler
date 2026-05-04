describe("plot_pem()", {
  it("returns a ggplot", {
    p <- plot_pem(pem_lag_correlations(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })

  it("errors on empty input", {
    expect_error(
      plot_pem(pem_lag_correlations(load_sample_visible(), min_pairs = 1e6)),
      "empty"
    )
  })
})

describe("plot_envelope()", {
  it("returns a ggplot", {
    p <- plot_envelope(exertion_envelope(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })
})

describe("plot_pacing()", {
  it("returns a ggplot", {
    p <- plot_pacing(pacing_score(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })
})

describe("plot_crashes()", {
  it("returns a ggplot", {
    p <- plot_crashes(crash_episodes(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })
})

describe("plot_recovery()", {
  it("returns a ggplot", {
    p <- plot_recovery(recovery_trajectory(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })
})
