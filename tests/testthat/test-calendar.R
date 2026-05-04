describe("stability_calendar()", {
  it("covers every day in the export range", {
    v <- load_sample_visible()
    cal <- stability_calendar(v)
    expect_equal(
      as.integer(diff(range(cal$odate))) + 1L,
      nrow(cal)
    )
  })

  it("has a wday factor with 7 levels", {
    cal <- stability_calendar(load_sample_visible())
    expect_s3_class(cal$wday, "factor")
    expect_length(levels(cal$wday), 7L)
  })

  it("respects the week_start argument", {
    cal_mon <- stability_calendar(load_sample_visible(), week_start = 1L)
    cal_sun <- stability_calendar(load_sample_visible(), week_start = 7L)
    expect_equal(levels(cal_mon$wday)[1], "Mon")
    expect_equal(levels(cal_sun$wday)[1], "Sun")
  })

  it("keeps NA where no Stability Score is logged", {
    cal <- stability_calendar(load_sample_visible())
    expect_true(any(is.na(cal$value)))
  })
})
