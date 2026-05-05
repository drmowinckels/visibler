# Tracker volume by category

Counts observations per category. Funcap categories are excluded by
default since they are a separate questionnaire.

## Usage

``` r
category_counts(visible, exclude_funcap = TRUE)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- exclude_funcap:

  Whether to drop categories starting with `"Funcap"`.

## Value

A data frame with columns `category` and `n`, sorted from most to least
observations.

## Examples

``` r
v <- prepare_visible(visible_data)
category_counts(v)
#>            category    n
#> 1             Brain 6240
#> 2  Gastrointestinal 4179
#> 3       Measurement 3042
#> 4           Sensory 2689
#> 5              Pain 2595
#> 6           Muscles 1854
#> 7           General 1777
#> 8   Heart and Lungs 1751
#> 9             Sleep 1014
#> 10       Experience  971
#> 11        Cognitive  966
#> 12         Physical  959
#> 13           Social  878
#> 14        Emotional  858
```
