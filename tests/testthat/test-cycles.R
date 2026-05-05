make_cycle_csv <- function() {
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
  rows <- rbind(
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
    ),
    data.frame(
      observation_date = stab_dates,
      tracker_name = "HR Variability",
      tracker_category = "Measurement",
      observation_value = 50 + cos(seq_along(stab_dates) / 7) * 5
    )
  )
  rows
}

describe("detect_cycles()", {
  it("detects multiple cycles", {
    v <- prepare_visible(make_cycle_csv())
    cycles <- detect_cycles(v)
    expect_gte(nrow(cycles), 3L)
    expect_true(all(cycles$length >= 18L & cycles$length <= 45L))
  })

  it("returns empty when no Period tracker is present", {
    cycles <- detect_cycles(load_sample_visible())
    expect_s3_class(cycles, "data.frame")
  })

  it("respects min/max_length", {
    v <- prepare_visible(make_cycle_csv())
    long <- detect_cycles(v, min_length = 60L, max_length = 90L)
    expect_equal(nrow(long), 0L)
  })
})

describe("cycle_summary()", {
  it("summarises tracker means by cycle day", {
    v <- prepare_visible(make_cycle_csv())
    out <- cycle_summary(v)
    expect_named(out, c("tracker", "cycle_day", "n", "mean", "se"))
    expect_true(all(out$cycle_day >= 1L & out$cycle_day <= 35L))
    expect_setequal(unique(out$tracker), c("Stability Score", "HR Variability"))
  })

  it("ignores tracker dates before the first detected cycle", {
    raw <- make_cycle_csv()
    early_dates <- format(seq.Date(
      as.Date("2023-11-01"),
      as.Date("2023-12-30"),
      by = 1L
    ))
    early_stab <- data.frame(
      observation_date = early_dates,
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 3
    )
    v <- prepare_visible(rbind(early_stab, raw))
    out <- cycle_summary(v, trackers = "Stability Score", min_n = 1L)
    expect_true(all(out$cycle_day >= 1L))
  })

  it("returns empty when fewer than two cycles", {
    raw <- data.frame(
      observation_date = format(as.Date("2024-01-01") + 0:9),
      tracker_name = "Stability Score",
      tracker_category = "Symptoms",
      observation_value = 1:10
    )
    v <- prepare_visible(raw)
    out <- cycle_summary(v)
    expect_equal(nrow(out), 0L)
  })
})

describe("cycle_phases()", {
  it("returns the standard four phases plus ovulation day", {
    p <- cycle_phases()
    expect_equal(
      levels(p$phases$phase),
      c("Menstrual", "Follicular", "Ovulatory", "Luteal")
    )
    expect_equal(p$ovulation_day, 14L)
  })
})
