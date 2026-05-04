describe("plot_cycle_summary()", {
  it("returns a ggplot when cycles are available", {
    raw <- {
      bleed_starts <- as.Date(c(
        "2024-01-01",
        "2024-01-29",
        "2024-02-26",
        "2024-03-25"
      ))
      bleeds <- unlist(lapply(bleed_starts, function(s) {
        format(seq.Date(s, s + 4, by = 1L))
      }))
      stab_dates <- format(seq.Date(
        as.Date("2024-01-01"),
        as.Date("2024-04-30"),
        by = 1L
      ))
      rbind(
        data.frame(
          observation_date = bleeds,
          tracker_name = "Period",
          tracker_category = "Symptoms",
          observation_value = 2L
        ),
        data.frame(
          observation_date = stab_dates,
          tracker_name = "Stability Score",
          tracker_category = "Symptoms",
          observation_value = 3 + sin(seq_along(stab_dates) / 10)
        )
      )
    }
    v <- prepare_visible(raw)
    p <- plot_cycle_summary(cycle_summary(v, trackers = "Stability Score"))
    expect_s3_class(p, "ggplot")
  })

  it("errors on empty input", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:9),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 1:10
    )
    empty <- cycle_summary(prepare_visible(raw))
    expect_error(plot_cycle_summary(empty), "empty")
  })
})

describe("plot_funcap()", {
  it("returns a ggplot when Funcap entries exist", {
    p <- plot_funcap(funcap_daily(load_sample_visible()))
    expect_s3_class(p, "ggplot")
  })

  it("errors on empty input", {
    expect_error(
      plot_funcap(funcap_daily(prepare_visible(data.frame(
        observation_date = "2024-01-01",
        tracker_name = "Stability Score",
        tracker_category = "Symptoms",
        observation_value = 3
      )))),
      "empty"
    )
  })
})
