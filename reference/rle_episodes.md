# Episodes from a logical flag

Episodes from a logical flag

## Usage

``` r
rle_episodes(flag, dates)
```

## Arguments

- flag:

  Logical vector. `NA` is treated as `FALSE`.

- dates:

  Date vector aligned with `flag`.

## Value

`NULL` if no `TRUE` runs are present, otherwise a data frame with one
row per episode and columns `start`, `end`, `length`.

## Examples

``` r
dates <- as.Date("2024-01-01") + 0:6
rle_episodes(c(TRUE, TRUE, FALSE, TRUE, FALSE, TRUE, TRUE), dates)
#>        start        end length
#> 1 2024-01-01 2024-01-02      2
#> 2 2024-01-04 2024-01-04      1
#> 3 2024-01-06 2024-01-07      2
```
