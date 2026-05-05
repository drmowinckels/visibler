# Plot cycle-aligned tracker means

Faceted line + ribbon chart of [`cycle_summary()`](cycle_summary.md)
output, with optional phase bands and an ovulation marker from
[`cycle_phases()`](cycle_phases.md).

## Usage

``` r
plot_cycle_summary(cycle_summary, show_phases = TRUE, show_ovulation = TRUE)
```

## Arguments

- cycle_summary:

  Data frame from [`cycle_summary()`](cycle_summary.md).

- show_phases:

  Whether to overlay the textbook phase bands. Defaults to `TRUE`.

- show_ovulation:

  Whether to draw the ovulation marker. Defaults to `TRUE`.

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_cycle_summary(cycle_summary(v))
```
