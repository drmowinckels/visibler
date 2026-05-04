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
#' @param raw A data frame from [read_visible()], or a character scalar /
#'   path that will be passed through [read_visible()].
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
  if (is.character(raw) && length(raw) == 1L) {
    raw <- if (file.exists(raw)) {
      read_visible(path = raw)
    } else {
      read_visible(text = raw)
    }
  }
  required <- c(
    "observation_date",
    "tracker_name",
    "tracker_category",
    "observation_value"
  )
  missing <- setdiff(required, names(raw))
  if (length(missing) > 0L) {
    stop(
      "`raw` is missing column(s): ",
      paste(missing, collapse = ", "),
      call. = FALSE
    )
  }

  notes <- raw[
    raw$tracker_name == "Note" &
      !is.na(raw$observation_value) &
      nchar(raw$observation_value) > 0,
    ,
    drop = FALSE
  ]
  notes <- data.frame(
    odate = as.Date(notes$observation_date),
    note = notes$observation_value,
    stringsAsFactors = FALSE
  )
  notes <- notes[order(notes$odate, decreasing = TRUE), , drop = FALSE]
  rownames(notes) <- NULL

  trackers <- raw[raw$tracker_name != "Note", , drop = FALSE]
  observations <- data.frame(
    odate = as.Date(trackers$observation_date),
    category = trackers$tracker_category,
    tracker = trackers$tracker_name,
    value = suppressWarnings(as.numeric(trackers$observation_value)),
    stringsAsFactors = FALSE
  )
  observations$tracker[observations$tracker == "HRV"] <- "HR Variability"

  if (nrow(observations) == 0L) {
    span_days <- 0L
    is_multi_year <- FALSE
    recent_cutoff <- as.Date(NA_character_)
    recent_label <- "all your data"
    recent <- observations
  } else {
    span_days <- as.integer(diff(range(observations$odate, na.rm = TRUE)))
    is_multi_year <- span_days >= multi_year_threshold
    recent_cutoff <- if (is_multi_year) {
      max(observations$odate, na.rm = TRUE) - 365L
    } else {
      min(observations$odate, na.rm = TRUE)
    }
    recent_label <- if (is_multi_year) {
      "your last 12 months"
    } else {
      "all your data"
    }
    recent <- observations[observations$odate >= recent_cutoff, , drop = FALSE]
  }
  rownames(recent) <- NULL
  rownames(observations) <- NULL

  structure(
    list(
      observations = observations,
      notes = notes,
      span_days = span_days,
      is_multi_year = is_multi_year,
      recent_cutoff = recent_cutoff,
      recent_label = recent_label,
      recent = recent
    ),
    class = "visible"
  )
}

#' Print method for `visible` objects
#'
#' @param x A `visible` object.
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
print.visible <- function(x, ...) {
  obs <- x$observations
  cat("<visible export>\n")
  cat(sprintf(
    "  observations : %s rows over %d days\n",
    format(nrow(obs), big.mark = ","),
    length(unique(obs$odate))
  ))
  cat(sprintf(
    "  trackers     : %d  |  categories : %d  |  notes : %d\n",
    length(unique(obs$tracker)),
    length(unique(obs$category)),
    nrow(x$notes)
  ))
  if (nrow(obs) > 0L) {
    cat(sprintf(
      "  span         : %s -> %s (%d days, %s)\n",
      format(min(obs$odate, na.rm = TRUE)),
      format(max(obs$odate, na.rm = TRUE)),
      x$span_days,
      if (x$is_multi_year) "multi-year" else "single-year"
    ))
    cat(sprintf(
      "  recent       : from %s (%s)\n",
      format(x$recent_cutoff),
      x$recent_label
    ))
  } else {
    cat("  span         : <no observations>\n")
  }
  invisible(x)
}

is_visible <- function(x) inherits(x, "visible")

require_visible <- function(x, arg = "visible") {
  if (!is_visible(x)) {
    stop(
      sprintf("`%s` must be a <visible> object from prepare_visible().", arg),
      call. = FALSE
    )
  }
  invisible(x)
}
