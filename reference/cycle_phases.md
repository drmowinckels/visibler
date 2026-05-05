# Standard menstrual cycle phases

Returns the conventional textbook day ranges and ovulation day used as a
frame for reading [`cycle_summary()`](cycle_summary.md) output.

## Usage

``` r
cycle_phases()
```

## Value

A list with elements `phases` (data frame with `phase`, `xmin`, `xmax`)
and `ovulation_day` (integer).

## Examples

``` r
cycle_phases()
#> $phases
#>        phase xmin xmax
#> 1  Menstrual  0.5  5.5
#> 2 Follicular  5.5 13.5
#> 3  Ovulatory 13.5 16.5
#> 4     Luteal 16.5 35.5
#> 
#> $ovulation_day
#> [1] 14
#> 
```
