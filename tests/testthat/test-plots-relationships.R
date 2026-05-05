describe("plot_correlations()", {
  it("returns a ggplot heatmap", {
    cm <- tracker_correlations(load_sample_matrix())
    p <- plot_correlations(cm)
    expect_s3_class(p, "ggplot")
  })

  it("errors on an empty matrix", {
    expect_error(
      plot_correlations(matrix(numeric(), nrow = 0L, ncol = 0L)),
      "non-empty"
    )
  })
})

describe("plot_clusters()", {
  it("returns a ggplot", {
    hc <- cluster_trackers(load_sample_matrix())
    p <- plot_clusters(hc)
    expect_s3_class(p, "ggplot")
  })

  it("errors on a non-hclust object", {
    expect_error(plot_clusters(list()), "hclust")
  })
})

describe("plot_compare()", {
  it("returns a patchwork composition", {
    cmp <- compare_trackers(
      load_sample_visible(),
      "HR Variability",
      "Stability Score"
    )
    out <- plot_compare(cmp)
    expect_s3_class(out, "patchwork")
  })
})

describe("plot_anomalies()", {
  it("returns a ggplot", {
    p <- plot_anomalies(anomaly_days(load_sample_matrix()))
    expect_s3_class(p, "ggplot")
  })

  it("errors on empty input", {
    expect_error(
      plot_anomalies(anomaly_days(matrix(numeric(), nrow = 0L, ncol = 0L))),
      "empty"
    )
  })
})

describe("plot_overlay()", {
  it("returns a ggplot for the default (un-faceted) layout", {
    ov <- tracker_overlay(
      load_sample_visible(),
      c("HR Variability", "Stability Score")
    )
    p <- plot_overlay(ov)
    expect_s3_class(p, "ggplot")
  })

  it("facets by tracker when facet = TRUE", {
    ov <- tracker_overlay(
      load_sample_visible(),
      c("HR Variability", "Resting HR", "Stability Score")
    )
    p <- plot_overlay(ov, facet = TRUE)
    expect_s3_class(p$facet, "FacetWrap")
  })

  it("errors on empty input", {
    empty <- list(scaled = data.frame(
      tracker = factor(),
      odate = as.Date(character()),
      value = numeric(),
      z = numeric()
    ))
    expect_error(plot_overlay(empty), "empty")
  })
})
