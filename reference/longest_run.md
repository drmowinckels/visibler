# Find the longest contiguous run of `TRUE`

Find the longest contiguous run of `TRUE`

## Usage

``` r
longest_run(flag, dates, values = NULL)
```

## Arguments

- flag:

  Logical vector. `NA` is treated as `FALSE`.

- dates:

  Date vector aligned with `flag`.

- values:

  Optional numeric vector aligned with `flag`. When supplied, the mean
  of `values` over the longest run is returned in `$mean`.

## Value

`NULL` if no `TRUE` runs are present, otherwise a list with elements
`start`, `end`, `length`, and (if `values` was supplied) `mean`.

## Examples

``` r
dates <- as.Date("2024-01-01") + 0:9
flag  <- c(FALSE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE, FALSE, TRUE, FALSE)
longest_run(flag, dates)
#> $start
#> [1] "2024-01-05"
#> 
#> $end
#> [1] "2024-01-07"
#> 
#> $length
#> [1] 3
#> 
```
