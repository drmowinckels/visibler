# Best and hardest stretches of stability

Identifies the longest runs of days where smoothed Stability Score sits
clearly above ("most stable") or below ("hardest") its overall median.

## Usage

``` r
stability_stretches(visible, margin = 0.25, min_days = 21L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- margin:

  Numeric distance from the median required to flag a day as above or
  below. Defaults to 0.25 (~5 percent of the 1-5 scale).

- min_days:

  Minimum number of Stability Score observations required to compute
  stretches. Defaults to 21.

## Value

A list with elements `best`, `worst` (each `NULL` or the result of
[`longest_run()`](longest_run.md)), `median` (the overall smoothed
median), and `margin`. If too few observations are available, `best` and
`worst` are `NULL` and `median` is `NA_real_`.

## Details

Daily Stability Score values are gap-filled to a continuous date
sequence and smoothed with a 7-day centred mean (requiring at least four
non-missing values per window). A run is flagged when the smoothed value
is more than `margin` units away from the median.

## Examples

``` r
v <- prepare_visible(visible_data)
stability_stretches(v)
#> $best
#> $best$start
#> [1] "2024-08-01"
#> 
#> $best$end
#> [1] "2024-12-17"
#> 
#> $best$length
#> [1] 139
#> 
#> $best$mean
#> [1] 3.209438
#> 
#> 
#> $worst
#> $worst$start
#> [1] "2023-07-24"
#> 
#> $worst$end
#> [1] "2023-08-31"
#> 
#> $worst$length
#> [1] 39
#> 
#> $worst$mean
#> [1] 1.640232
#> 
#> 
#> $median
#> [1] 2.25
#> 
#> $margin
#> [1] 0.25
#> 
```
