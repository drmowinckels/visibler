describe("tracker_correlations()", {
  it("returns a square matrix matching the input columns", {
    m <- load_sample_matrix()
    cm <- tracker_correlations(m)
    expect_equal(dim(cm), c(ncol(m), ncol(m)))
    expect_setequal(rownames(cm), colnames(m))
  })

  it("places NA on the diagonal", {
    cm <- tracker_correlations(load_sample_matrix())
    expect_true(all(is.na(diag(cm))))
  })

  it("preserves order when reorder = FALSE", {
    m <- load_sample_matrix()
    cm <- tracker_correlations(m, reorder = FALSE)
    expect_equal(rownames(cm), colnames(m))
  })

  it("supports spearman correlations", {
    cm <- tracker_correlations(load_sample_matrix(), method = "spearman")
    expect_equal(
      dim(cm),
      c(ncol(load_sample_matrix()), ncol(load_sample_matrix()))
    )
  })

  it("errors on too few columns", {
    m <- load_sample_matrix()[, 1, drop = FALSE]
    expect_error(tracker_correlations(m), "at least two columns")
  })
})

describe("cluster_trackers()", {
  it("returns an hclust object", {
    hc <- cluster_trackers(load_sample_matrix())
    expect_s3_class(hc, "hclust")
  })

  it("errors with fewer than three columns", {
    m <- load_sample_matrix()[, 1:2, drop = FALSE]
    expect_error(cluster_trackers(m), "at least three columns")
  })
})
