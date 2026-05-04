describe("funcap_daily()", {
  it("returns daily means with a domain-ordered factor", {
    out <- funcap_daily(load_sample_visible())
    expect_s3_class(out, "data.frame")
    expect_named(out, c("domain", "odate", "value"))
    expect_s3_class(out$domain, "factor")
  })

  it("strips the Funcap_ prefix", {
    out <- funcap_daily(load_sample_visible())
    expect_false(any(grepl("^Funcap_", levels(out$domain))))
  })

  it("returns empty when no Funcap entries exist", {
    raw <- data.frame(
      observation_date = "2024-01-01",
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 3
    )
    v <- prepare_visible(raw)
    out <- funcap_daily(v)
    expect_equal(nrow(out), 0L)
  })

  it("orders panels by recent mean (most-limited first)", {
    out <- funcap_daily(load_sample_visible(), recent_days = 30L)
    domain_order <- levels(out$domain)
    recent_cut <- max(out$odate) - 30L
    recent <- aggregate(value ~ domain, out[out$odate >= recent_cut, ], mean)
    recent <- recent[match(domain_order, as.character(recent$domain)), ]
    expect_true(all(diff(recent$value) <= 1e-9))
  })
})
