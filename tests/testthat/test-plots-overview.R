describe("plot_category_counts()", {
  it("returns a ggplot", {
    p <- plot_category_counts(load_sample_visible())
    expect_s3_class(p, "ggplot")
  })
})

describe("plot_stability_calendar()", {
  it("returns a ggplot using a tile geom", {
    p <- plot_stability_calendar(load_sample_visible())
    expect_s3_class(p, "ggplot")
    geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1L))
    expect_true("GeomTile" %in% geoms)
  })
})

describe("plot_trends()", {
  it("returns a ggplot with one facet per tracker", {
    v <- load_sample_visible()
    p <- plot_trends(v)
    expect_s3_class(p, "ggplot")
    expect_s3_class(p$facet, "FacetWrap")
  })

  it("overlays best/worst stretches when supplied", {
    v <- load_sample_visible()
    p_plain <- plot_trends(v)
    p_band <- plot_trends(v, stretches = stability_stretches(v))
    expect_gte(length(p_band$layers), length(p_plain$layers))
  })
})

describe("plot_burden()", {
  it("returns a ggplot", {
    burden <- daily_burden(load_sample_matrix())
    p <- plot_burden(burden)
    expect_s3_class(p, "ggplot")
  })

  it("errors on empty input", {
    empty <- daily_burden(matrix(numeric(), nrow = 0L, ncol = 0L))
    expect_error(plot_burden(empty), "empty")
  })
})

describe("plot_change_points()", {
  it("returns a ggplot when no breaks are detected", {
    v <- load_sample_visible()
    cps <- detect_change_points(v, max_breaks = 1L)
    p <- plot_change_points(v, change_points = cps)
    expect_s3_class(p, "ggplot")
  })

  it("computes change points when none supplied", {
    p <- plot_change_points(load_sample_visible())
    expect_s3_class(p, "ggplot")
  })
})
