describe("longest_run()", {
  it("returns NULL when no TRUE values are present", {
    expect_null(longest_run(c(FALSE, FALSE), as.Date("2024-01-01") + 0:1))
  })

  it("returns NULL on an all-NA flag", {
    expect_null(longest_run(c(NA, NA), as.Date("2024-01-01") + 0:1))
  })

  it("finds the longest run", {
    dates <- as.Date("2024-01-01") + 0:9
    flag <- c(FALSE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE, FALSE, TRUE, FALSE)
    out <- longest_run(flag, dates)
    expect_equal(out$length, 3L)
    expect_equal(out$start, as.Date("2024-01-05"))
    expect_equal(out$end, as.Date("2024-01-07"))
  })

  it("returns mean of values over the longest run", {
    dates <- as.Date("2024-01-01") + 0:4
    flag <- c(TRUE, TRUE, TRUE, FALSE, TRUE)
    values <- c(1, 2, 3, 99, 5)
    out <- longest_run(flag, dates, values)
    expect_equal(out$mean, 2)
  })

  it("treats NA as FALSE", {
    dates <- as.Date("2024-01-01") + 0:3
    out <- longest_run(c(TRUE, NA, TRUE, TRUE), dates)
    expect_equal(out$length, 2L)
  })
})

describe("rle_episodes()", {
  it("returns NULL when no TRUE values are present", {
    expect_null(rle_episodes(c(FALSE, FALSE), as.Date("2024-01-01") + 0:1))
  })

  it("returns one row per episode", {
    dates <- as.Date("2024-01-01") + 0:6
    out <- rle_episodes(c(TRUE, TRUE, FALSE, TRUE, FALSE, TRUE, TRUE), dates)
    expect_equal(nrow(out), 3L)
    expect_equal(out$length, c(2L, 1L, 2L))
    expect_equal(out$start[1], as.Date("2024-01-01"))
    expect_equal(out$end[1], as.Date("2024-01-02"))
  })
})
