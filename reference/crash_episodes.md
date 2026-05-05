# Crash episodes

Treats each consecutive run of `Crash` days as one episode and labels it
by run length (mild = 1 day, moderate = 2-3 days, severe = 4+).

## Usage

``` r
crash_episodes(visible, mild = 1L, moderate = 3L, window = c("recent", "all"))
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- mild:

  Maximum length (inclusive) for a "Mild" episode. Defaults to 1.

- moderate:

  Maximum length (inclusive) for a "Moderate" episode. Defaults to 3.

- window:

  One of `"recent"` (default) or `"all"`.

## Value

A data frame with columns `start` (Date), `length` (integer days) and
`severity` (ordered factor with levels `"Mild"`, `"Moderate"`,
`"Severe"`). Empty if no crash episodes are logged.

## Examples

``` r
v <- prepare_visible(visible_data)
crash_episodes(v)
#>         start length severity
#> 1  2025-04-30      4   Severe
#> 2  2025-05-05      1     Mild
#> 3  2025-05-08      1     Mild
#> 4  2025-05-10      3 Moderate
#> 5  2025-05-14      1     Mild
#> 6  2025-05-17      1     Mild
#> 7  2025-05-19      1     Mild
#> 8  2025-05-21      1     Mild
#> 9  2025-05-24      2 Moderate
#> 10 2025-05-28      1     Mild
#> 11 2025-06-05      1     Mild
#> 12 2025-06-07      1     Mild
#> 13 2025-06-09      1     Mild
#> 14 2025-06-14      1     Mild
#> 15 2025-06-16      1     Mild
#> 16 2025-06-20      1     Mild
#> 17 2025-06-22      2 Moderate
#> 18 2025-06-25      2 Moderate
#> 19 2025-06-29      1     Mild
#> 20 2025-07-03      3 Moderate
#> 21 2025-07-09      1     Mild
#> 22 2025-07-11      1     Mild
#> 23 2025-07-13      1     Mild
#> 24 2025-07-15      1     Mild
#> 25 2025-07-19      1     Mild
#> 26 2025-07-24      1     Mild
#> 27 2025-07-26      2 Moderate
#> 28 2025-08-01      1     Mild
#> 29 2025-08-21      2 Moderate
#> 30 2025-08-24      3 Moderate
#> 31 2025-08-28      1     Mild
#> 32 2025-08-30      1     Mild
#> 33 2025-09-01      1     Mild
#> 34 2025-09-03      1     Mild
#> 35 2025-09-11      2 Moderate
#> 36 2025-09-15      1     Mild
#> 37 2025-09-19      1     Mild
#> 38 2025-09-21      1     Mild
#> 39 2025-09-24      1     Mild
#> 40 2025-09-27      1     Mild
#> 41 2025-09-29      1     Mild
#> 42 2025-10-05      1     Mild
#> 43 2025-10-07      2 Moderate
#> 44 2025-10-12      2 Moderate
#> 45 2025-10-15      4   Severe
#> 46 2025-10-29      1     Mild
#> 47 2025-11-06      1     Mild
#> 48 2025-11-09      2 Moderate
#> 49 2025-11-14      1     Mild
#> 50 2025-11-26      1     Mild
#> 51 2025-11-28      1     Mild
#> 52 2025-12-08      1     Mild
#> 53 2025-12-11      1     Mild
#> 54 2025-12-17      1     Mild
#> 55 2025-12-19      2 Moderate
#> 56 2025-12-22      4   Severe
#> 57 2025-12-27      1     Mild
#> 58 2025-12-29      5   Severe
#> 59 2026-01-06      2 Moderate
#> 60 2026-01-15      1     Mild
#> 61 2026-01-22      1     Mild
#> 62 2026-01-25      1     Mild
#> 63 2026-01-31      1     Mild
#> 64 2026-02-04      1     Mild
#> 65 2026-02-06      1     Mild
#> 66 2026-02-09      1     Mild
#> 67 2026-02-11      3 Moderate
#> 68 2026-02-18      1     Mild
#> 69 2026-02-24      1     Mild
#> 70 2026-02-26      1     Mild
#> 71 2026-02-28      1     Mild
#> 72 2026-03-02      1     Mild
#> 73 2026-03-04      2 Moderate
#> 74 2026-03-11      4   Severe
#> 75 2026-03-25      1     Mild
#> 76 2026-03-27      1     Mild
#> 77 2026-04-02      1     Mild
#> 78 2026-04-15      1     Mild
```
