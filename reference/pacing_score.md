# Rolling pacing score

For each day, compares a `k`-day rolling mean of total demand against a
`k`-day rolling mean of Stability Score, both standardised. Negative
values mean "pushing past the envelope"; positive values mean "resting
within it".

## Usage

``` r
pacing_score(
  visible,
  trackers = exertion_trackers(),
  k = 7L,
  min_k = 4L,
  window = c("recent", "all")
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- trackers:

  Demand trackers. Defaults to
  [`exertion_trackers()`](exertion_trackers.md).

- k:

  Window length in days. Defaults to 7.

- min_k:

  Minimum non-missing observations within a window. Defaults to 4.

- window:

  One of `"recent"` (default) or `"all"`.

## Value

A data frame with columns `odate`, `total_ex`, `stab`, `load_k`,
`cap_k`, `pacing` (numeric, scaled). Empty if fewer than two demand
trackers or no Stability Score is available.

## Examples

``` r
v <- prepare_visible(visible_data)
head(pacing_score(v))
#>        odate Physically active Mentally demanding Socially demanding
#> 1 2025-04-30                 2                  3                  1
#> 2 2025-05-01                 2                  2                  1
#> 3 2025-05-02                 3                  3                 NA
#> 4 2025-05-03                 2                  2                  1
#> 5 2025-05-04                 3                  3                  1
#> 6 2025-05-05                 2                  1                  0
#>   Emotionally stressful stab total_ex load_k cap_k     pacing
#> 1                     1    3        7     NA    NA         NA
#> 2                     1    3        6     NA    NA         NA
#> 3                     0    3       NA     NA    NA         NA
#> 4                     0    3        5     NA     3         NA
#> 5                     0    3        7   6.25     3 -0.3234266
#> 6                     1   NA        4   5.80     3  0.1014293
```
