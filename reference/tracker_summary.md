# Single-tracker detail

Slices the export to one tracker and returns a list with three views of
it: the trend over time, the value distribution, and the daily pattern
by weekday. Binary trackers (only 0/1 values) are summarised as weekly
positive rate and counts.

## Usage

``` r
tracker_summary(visible, tracker, week_start = 1L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- tracker:

  Tracker name (e.g. `"Stability Score"`).

- week_start:

  Integer day the week starts on. Defaults to 1 (Monday).

## Value

A list:

- `trend` - data frame for trend (columns differ by binary vs numeric;
  see Details)

- `dist` - data frame for distribution

- `weekday` - data frame for the by-weekday view

- `summary` - one-row data frame with summary stats

- `is_binary` - logical

For numeric trackers, `trend` has columns `odate`, `value`; `dist` has
`value`; `weekday` has `wday`, `value`. For binary trackers, `trend` has
`week`, `rate`; `dist` has `value`, `n`; `weekday` has `wday`, `rate`.

## Examples

``` r
v <- prepare_visible(visible_data)
td <- tracker_summary(v, "Stability Score")
td$summary
#>           tracker n_obs      first       last min max median q25 q75
#> 1 Stability Score  1014 2023-05-01 2026-04-28   1   5      2   2   3
```
