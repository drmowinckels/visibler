# Plot a single-tracker detail panel

Three views of one tracker – trend over time, distribution, and
day-of-week – composed into one figure with **patchwork**.

## Usage

``` r
plot_tracker(visible, tracker)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- tracker:

  Tracker name to summarise.

## Value

A `patchwork` object (a `ggplot` subclass).

## Examples

``` r
v <- prepare_visible(visible_data)
plot_tracker(v, "Stability Score")
```
