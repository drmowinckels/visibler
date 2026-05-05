# Detect menstrual cycles

Detects cycles from the `Period` tracker. A cycle starts on the first
day of bleeding (a `Period` value \> 0) and ends the day before the next
bleed begins (or the last logged date). Cycles shorter than `min_length`
or longer than `max_length` are discarded as likely incomplete or
merged.

## Usage

``` r
detect_cycles(visible, min_length = 18L, max_length = 45L, gap_days = 2L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- min_length:

  Minimum cycle length in days to retain. Defaults to 18.

- max_length:

  Maximum cycle length in days to retain. Defaults to 45.

- gap_days:

  Minimum days between bleeds for them to count as separate cycles
  (filters out same-cycle gaps). Defaults to 2.

## Value

A data frame with columns `cycle_id`, `start`, `end`, `length`. Empty
data frame if fewer than two cycles can be detected.

## Examples

``` r
v <- prepare_visible(visible_data)
detect_cycles(v)
#>    cycle_id      start        end length
#> 1         1 2023-05-01 2023-05-28     28
#> 2         2 2023-05-29 2023-06-25     28
#> 3         3 2023-06-26 2023-07-23     28
#> 4         4 2023-07-24 2023-08-20     28
#> 5         5 2023-08-21 2023-09-17     28
#> 6         6 2023-09-18 2023-10-15     28
#> 7         7 2023-10-16 2023-11-12     28
#> 8         8 2023-11-13 2023-12-10     28
#> 9         9 2023-12-11 2024-01-07     28
#> 10       10 2024-01-08 2024-02-04     28
#> 11       11 2024-02-05 2024-03-03     28
#> 12       12 2024-03-04 2024-03-31     28
#> 13       13 2024-04-01 2024-04-28     28
#> 14       14 2024-04-29 2024-05-26     28
#> 15       15 2024-05-27 2024-06-23     28
#> 16       16 2024-06-24 2024-07-21     28
#> 17       17 2024-07-22 2024-08-18     28
#> 18       18 2024-08-19 2024-09-16     29
#> 19       19 2024-09-17 2024-10-13     27
#> 20       20 2024-10-14 2024-11-10     28
#> 21       21 2024-11-11 2024-12-08     28
#> 22       22 2024-12-09 2025-01-05     28
#> 23       23 2025-01-06 2025-02-02     28
#> 24       24 2025-02-03 2025-03-02     28
#> 25       25 2025-03-03 2025-03-30     28
#> 26       26 2025-03-31 2025-04-27     28
#> 27       27 2025-04-28 2025-05-25     28
#> 28       28 2025-05-26 2025-06-22     28
#> 29       29 2025-06-23 2025-07-20     28
#> 30       30 2025-07-21 2025-08-17     28
#> 31       31 2025-08-18 2025-09-14     28
#> 32       32 2025-09-15 2025-10-12     28
#> 33       33 2025-10-13 2025-11-09     28
#> 34       34 2025-11-10 2025-12-07     28
#> 35       35 2025-12-08 2026-01-04     28
#> 36       36 2026-01-05 2026-02-01     28
#> 37       37 2026-02-02 2026-03-01     28
#> 38       38 2026-03-02 2026-03-29     28
#> 39       39 2026-03-30 2026-04-26     28
```
