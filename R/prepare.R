#' Prepare a Visible export for analysis
#'
#' Splits the raw export into a tidy observations table and a notes table,
#' and computes the date span and "recent window" used by downstream
#' analyses.
#'
#' Notes (rows where `tracker_name == "Note"`) are separated out. The HRV
#' tracker name is normalised from `"HRV"` to `"HR Variability"` to match
#' the user-facing label used elsewhere in the export.
#'
#' @param raw A data frame from [read_visible()], or a character scalar.
#'   A scalar containing a newline is treated as raw CSV text; anything
#'   else is treated as a file path. Both are forwarded to [read_visible()].
#' @param multi_year_threshold Number of days at which the dataset is
#'   considered multi-year. Defaults to 540 (~18 months), matching the
#'   threshold used in the Visible Explorer site.
#'
#' @return An object of class `"visible"` (a list) with elements:
#'   * `observations` - tidy data frame with columns `odate` (Date),
#'     `category`, `tracker`, `value` (numeric).
#'   * `notes` - data frame with columns `odate` and `note`, ordered most
#'     recent first.
#'   * `span_days` - integer span between earliest and latest observation.
#'   * `is_multi_year` - logical, `TRUE` when the span exceeds the
#'     threshold.
#'   * `recent_cutoff` - Date marking the start of the "recent" window.
#'   * `recent_label` - human-readable label for the window.
#'   * `recent` - subset of `observations` from `recent_cutoff` onwards.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' v$span_days
#'
#' @export
prepare_visible <- function(raw, multi_year_threshold = 540L) {
  raw <- coerce_to_raw_frame(raw)
  validate_raw_columns(raw)
  notes <- extract_notes(raw)
  observations <- extract_observations(raw)
  window <- recent_window(observations$odate, multi_year_threshold)
  recent <- reset_rownames(
    observations[observations$odate >= window$recent_cutoff, , drop = FALSE]
  )
  structure(
    list(
      observations = observations,
      notes = notes,
      span_days = window$span_days,
      is_multi_year = window$is_multi_year,
      recent_cutoff = window$recent_cutoff,
      recent_label = window$recent_label,
      recent = recent
    ),
    class = "visible"
  )
}

coerce_to_raw_frame <- function(raw) {
  if (!is.character(raw) || length(raw) != 1L) {
    return(raw)
  }
  if (grepl("\n", raw, fixed = TRUE)) {
    return(read_visible(text = raw))
  }
  read_visible(path = raw)
}

validate_raw_columns <- function(raw) {
  required <- c(
    "observation_date",
    "tracker_name",
    "tracker_category",
    "observation_value"
  )
  missing <- setdiff(required, names(raw))
  if (length(missing) == 0L) {
    return(invisible(raw))
  }
  cli::cli_abort(
    "{.arg raw} is missing column(s): {.field {missing}}.",
    call = NULL
  )
}

extract_notes <- function(raw) {
  notes <- raw[
    raw$tracker_name == "Note" &
      !is.na(raw$observation_value) &
      nchar(raw$observation_value) > 0,
    ,
    drop = FALSE
  ]
  out <- data.frame(
    odate = as.Date(notes$observation_date),
    note = notes$observation_value,
    stringsAsFactors = FALSE
  )
  out <- out[order(out$odate, decreasing = TRUE), , drop = FALSE]
  reset_rownames(out)
}

extract_observations <- function(raw) {
  trackers <- raw[raw$tracker_name != "Note", , drop = FALSE]
  raw_value <- trackers$observation_value
  parsed_value <- suppressWarnings(as.numeric(raw_value))
  warn_unparseable(raw_value, parsed_value)
  observations <- data.frame(
    odate = as.Date(trackers$observation_date),
    category = trackers$tracker_category,
    tracker = trackers$tracker_name,
    value = parsed_value,
    stringsAsFactors = FALSE
  )
  observations$tracker[observations$tracker == "HRV"] <- "HR Variability"
  reset_rownames(observations)
}

warn_unparseable <- function(raw_value, parsed_value) {
  bad <- !is.na(raw_value) & nzchar(raw_value) & is.na(parsed_value)
  if (!any(bad)) {
    return(invisible())
  }
  cli::cli_warn(
    c(
      "Dropped {sum(bad)} non-numeric {.field observation_value} row{?s}.",
      i = "First offender: {.val {raw_value[which(bad)[1L]]}}."
    ),
    call = NULL
  )
}

recent_window <- function(odate, multi_year_threshold) {
  if (length(odate) == 0L) {
    return(list(
      span_days = 0L,
      is_multi_year = FALSE,
      recent_cutoff = as.Date(NA_character_),
      recent_label = "all your data"
    ))
  }
  span_days <- as.integer(diff(range(odate, na.rm = TRUE)))
  is_multi_year <- span_days >= multi_year_threshold
  if (is_multi_year) {
    return(list(
      span_days = span_days,
      is_multi_year = TRUE,
      recent_cutoff = max(odate, na.rm = TRUE) - 365L,
      recent_label = "your last 12 months"
    ))
  }
  list(
    span_days = span_days,
    is_multi_year = FALSE,
    recent_cutoff = min(odate, na.rm = TRUE),
    recent_label = "all your data"
  )
}

reset_rownames <- function(df) {
  rownames(df) <- NULL
  df
}

#' Print method for `visible` objects
#'
#' @param x A `visible` object.
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
print.visible <- function(x, ...) {
  obs <- x$observations
  cli::cat_line("<visible export>")
  cli::cat_line(sprintf(
    "  observations : %s rows over %d days",
    format(nrow(obs), big.mark = ","),
    length(unique(obs$odate))
  ))
  cli::cat_line(sprintf(
    "  trackers     : %d  |  categories : %d  |  notes : %d",
    length(unique(obs$tracker)),
    length(unique(obs$category)),
    nrow(x$notes)
  ))
  if (nrow(obs) == 0L) {
    cli::cat_line("  span         : <no observations>")
    return(invisible(x))
  }
  cli::cat_line(sprintf(
    "  span         : %s -> %s (%d days, %s)",
    format(min(obs$odate, na.rm = TRUE)),
    format(max(obs$odate, na.rm = TRUE)),
    x$span_days,
    if (x$is_multi_year) "multi-year" else "single-year"
  ))
  cli::cat_line(sprintf(
    "  recent       : from %s (%s)",
    format(x$recent_cutoff),
    x$recent_label
  ))
  invisible(x)
}

is_visible <- function(x) inherits(x, "visible")

require_visible <- function(x, arg = "visible") {
  if (!is_visible(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a {.cls visible} object from {.fn prepare_visible}.",
      call = parent.frame()
    )
  }
  invisible(x)
}
