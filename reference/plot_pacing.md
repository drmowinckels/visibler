# Plot rolling pacing score

Filled-area chart of [`pacing_score()`](pacing_score.md) output, with
positive ("resting") and negative ("pushing") regions filled separately.

## Usage

``` r
plot_pacing(pacing)
```

## Arguments

- pacing:

  Data frame from [`pacing_score()`](pacing_score.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_pacing(pacing_score(v))
```
