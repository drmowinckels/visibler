# Plot tracker volume by category

Bar chart of [`category_counts()`](category_counts.md) output.
Categories are ordered by count.

## Usage

``` r
plot_category_counts(visible, exclude_funcap = TRUE)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- exclude_funcap:

  Whether to drop categories starting with `"Funcap"`.

## Value

A `ggplot` object.

## Examples

``` r
plot_category_counts(prepare_visible(visible_data))
```
