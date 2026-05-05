# Prepare a Visible export for analysis

Splits the raw export into a tidy observations table and a notes table,
and computes the date span and "recent window" used by downstream
analyses.

## Usage

``` r
prepare_visible(raw, multi_year_threshold = 540L)
```

## Arguments

- raw:

  A data frame from [`read_visible()`](read_visible.md), or a character
  scalar / path that will be passed through
  [`read_visible()`](read_visible.md).

- multi_year_threshold:

  Number of days at which the dataset is considered multi-year. Defaults
  to 540 (~18 months), matching the threshold used in the Visible
  Explorer site.

## Value

An object of class `"visible"` (a list) with elements:

- `observations` - tidy data frame with columns `odate` (Date),
  `category`, `tracker`, `value` (numeric).

- `notes` - data frame with columns `odate` and `note`, ordered most
  recent first.

- `span_days` - integer span between earliest and latest observation.

- `is_multi_year` - logical, `TRUE` when the span exceeds the threshold.

- `recent_cutoff` - Date marking the start of the "recent" window.

- `recent_label` - human-readable label for the window.

- `recent` - subset of `observations` from `recent_cutoff` onwards.

## Details

Notes (rows where `tracker_name == "Note"`) are separated out. The HRV
tracker name is normalised from `"HRV"` to `"HR Variability"` to match
the user-facing label used elsewhere in the export.

## Examples

``` r
v <- prepare_visible(visible_data)
v$span_days
#> [1] 1095
```
