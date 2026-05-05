# Plot crash episodes

Lollipop chart of [`crash_episodes()`](crash_episodes.md) output,
coloured by severity.

## Usage

``` r
plot_crashes(crashes)
```

## Arguments

- crashes:

  Data frame from [`crash_episodes()`](crash_episodes.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_crashes(crash_episodes(v))
```
