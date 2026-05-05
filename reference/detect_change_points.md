# Detect change points in core trackers

Scans the daily mean series for each requested tracker for moments where
the typical value clearly stepped up or down, using
[`changepoint::cpt.mean()`](https://rdrr.io/pkg/changepoint/man/cpt.mean.html)
with the BinSeg method. The number of breakpoints considered scales with
the dataset's span.

## Usage

``` r
detect_change_points(
  visible,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  max_breaks = NULL,
  min_obs = 20L
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- trackers:

  Character vector of tracker names to scan. Defaults to the three core
  measurements used in the Visible Explorer.

- max_breaks:

  Maximum number of change points to consider per tracker. If `NULL`
  (default), scales between 2 and 6 with the dataset span (~2 per year
  of data).

- min_obs:

  Minimum number of non-missing daily values required to run
  change-point detection on a tracker. Defaults to 20.

## Value

A data frame with one row per detected change point and columns
`tracker`, `odate`, `value` (the daily mean on that date). Empty data
frame if no change points are detected.

## Examples

``` r
v <- prepare_visible(visible_data)
detect_change_points(v)
#>            tracker      odate value
#> 1   HR Variability 2024-08-02    49
#> 2   HR Variability 2024-12-10    58
#> 3   HR Variability 2025-04-23    47
#> 4   HR Variability 2025-10-06    53
#> 5   HR Variability 2025-12-16    59
#> 6   HR Variability 2026-02-22    55
#> 7       Resting HR 2024-02-25    66
#> 8       Resting HR 2024-03-31    70
#> 9       Resting HR 2024-08-02    74
#> 10      Resting HR 2024-12-11    66
#> 11      Resting HR 2025-04-24    74
#> 12      Resting HR 2026-02-27    72
#> 13 Stability Score 2024-07-31     2
#> 14 Stability Score 2024-12-16     3
#> 15 Stability Score 2025-04-25     2
#> 16 Stability Score 2026-03-19     3
```
