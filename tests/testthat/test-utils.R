describe("pivot_wider_simple()", {
  it("widens a long frame into one column per name", {
    long <- data.frame(
      id = c(1L, 1L, 2L, 2L),
      key = c("a", "b", "a", "b"),
      value = c(10, 20, 30, 40)
    )
    wide <- visibler:::pivot_wider_simple(
      long,
      names_from = "key",
      values_from = "value"
    )
    expect_setequal(names(wide), c("id", "a", "b"))
    expect_equal(wide$a[wide$id == 1L], 10)
    expect_equal(wide$b[wide$id == 2L], 40)
  })

  it("preserves NA where a (id, name) combination is missing", {
    long <- data.frame(
      id = c(1L, 2L),
      key = c("a", "b"),
      value = c(10, 20)
    )
    wide <- visibler:::pivot_wider_simple(
      long,
      names_from = "key",
      values_from = "value"
    )
    expect_true(is.na(wide$b[wide$id == 1L]))
    expect_true(is.na(wide$a[wide$id == 2L]))
  })

  it("preserves names with separators", {
    long <- data.frame(
      id = c(1L, 1L),
      key = c("HR Variability", "Stability Score"),
      value = c(55, 3)
    )
    wide <- visibler:::pivot_wider_simple(
      long,
      names_from = "key",
      values_from = "value"
    )
    expect_true(all(c("HR Variability", "Stability Score") %in% names(wide)))
  })

  it("errors on duplicate (id, name) pairs", {
    dup <- data.frame(
      id = c(1L, 1L),
      key = c("a", "a"),
      value = c(10, 20)
    )
    expect_error(
      visibler:::pivot_wider_simple(
        dup,
        names_from = "key",
        values_from = "value"
      ),
      "[Dd]uplicate"
    )
  })

  it("errors when names_from / values_from are missing", {
    df <- data.frame(id = 1L, key = "a", value = 10)
    expect_error(
      visibler:::pivot_wider_simple(
        df,
        names_from = "missing",
        values_from = "value"
      ),
      "not found"
    )
    expect_error(
      visibler:::pivot_wider_simple(
        df,
        names_from = "key",
        values_from = "missing"
      ),
      "not found"
    )
  })

  it("errors when no id column remains", {
    df <- data.frame(key = "a", value = 10)
    expect_error(
      visibler:::pivot_wider_simple(
        df,
        names_from = "key",
        values_from = "value"
      ),
      "id"
    )
  })
})
