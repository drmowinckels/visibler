# Daily Funcap-27 values by domain

Extracts FUNCAP-27 entries (categories prefixed `"Funcap_"`), strips the
prefix to give a clean domain label, and averages by day. Optionally
returns the domains ordered by recent mean (most-limited first).

## Usage

``` r
funcap_daily(visible, recent_days = 30L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- recent_days:

  Window in days for the "recent mean" used to order domains. Defaults
  to 30.

## Value

A data frame with columns `odate`, `domain` (ordered factor by recent
mean) and `value` (numeric daily mean). Empty data frame if no Funcap
entries are present.

## Examples

``` r
v <- prepare_visible(visible_data)
head(funcap_daily(v))
#>    domain      odate    value
#> 1 hygiene 2023-05-01 3.333333
#> 2 hygiene 2023-05-31 3.000000
#> 3 hygiene 2023-06-30 3.666667
#> 4 hygiene 2023-07-30 3.333333
#> 5 hygiene 2023-08-29 4.000000
#> 6 hygiene 2023-09-28 3.333333
```
