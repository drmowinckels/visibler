# Stability calendar grid

Daily Stability Score laid out as a wall-calendar grid (one row per
weekday, one column per ISO week). Days without a Stability Score are
kept as `NA` so the caller can render them as muted tiles.

## Usage

``` r
stability_calendar(visible, week_start = 1L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- week_start:

  Integer day the week starts on (1 = Monday, 7 = Sunday). Defaults to 1
  (Monday), matching ISO 8601.

## Value

A data frame with one row per day in the export's date range and
columns:

- `odate` - Date

- `value` - mean Stability Score that day, or `NA`

- `week_start` - Date of the first day of that week

- `wday` - ordered factor weekday label

- `iso_week` - integer ISO week number (1-53)

- `iso_year` - integer ISO year

- `month` - integer month (1-12)

## Examples

``` r
v <- prepare_visible(visible_data)
head(stability_calendar(v))
#>        odate value week_start wday iso_week iso_year month
#> 1 2023-05-01     2 2023-05-01  Mon       18     2023     5
#> 2 2023-05-02     2 2023-05-01  Tue       18     2023     5
#> 3 2023-05-03     2 2023-05-01  Wed       18     2023     5
#> 4 2023-05-04     1 2023-05-01  Thu       18     2023     5
#> 5 2023-05-05     1 2023-05-01  Fri       18     2023     5
#> 6 2023-05-06     2 2023-05-01  Sat       18     2023     5
```
