#' Single-tracker detail
#'
#' Slices the export to one tracker and returns a list with three views of
#' it: the trend over time, the value distribution, and the daily pattern
#' by weekday. Binary trackers (only 0/1 values) are summarised as weekly
#' positive rate and counts.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param tracker Tracker name (e.g. `"Stability Score"`).
#' @param week_start Integer day the week starts on. Defaults to 1 (Monday).
#'
#' @return A list:
#'   * `trend`   - data frame for trend (columns differ by binary vs
#'     numeric; see Details)
#'   * `dist`    - data frame for distribution
#'   * `weekday` - data frame for the by-weekday view
#'   * `summary` - one-row data frame with summary stats
#'   * `is_binary` - logical
#'
#' For numeric trackers, `trend` has columns `odate`, `value`; `dist` has
#' `value`; `weekday` has `wday`, `value`. For binary trackers, `trend`
#' has `week`, `rate`; `dist` has `value`, `n`; `weekday` has `wday`,
#' `rate`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' td <- tracker_summary(v, "Stability Score")
#' td$summary
#'
#' @export
tracker_summary <- function(visible, tracker, week_start = 1L) {
  require_visible(visible)
  obs <- visible$observations
  sub <- obs[obs$tracker == tracker & !is.na(obs$value), , drop = FALSE]
  if (nrow(sub) == 0L) {
    cli::cli_abort("No observations for tracker {.val {tracker}}.")
  }
  shift <- (week_start - 1L) %% 7L
  sub$wday <- weekday_factor(sub$odate, shift)
  if (is_binary_tracker(sub$value)) {
    return(binary_tracker_summary(sub, tracker, shift))
  }
  numeric_tracker_summary(sub, tracker)
}

is_binary_tracker <- function(value) {
  uniq <- unique(value)
  length(uniq) == 2L && all(uniq %in% c(0, 1))
}

weekday_factor <- function(dates, shift) {
  weekday_labels <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
  ordered_labels <- weekday_labels[((seq_len(7L) - 1L + shift) %% 7L) + 1L]
  positions <- ((as.integer(format(dates, "%u")) - 1L - shift) %% 7L) + 1L
  factor(ordered_labels[positions], levels = ordered_labels, ordered = TRUE)
}

binary_tracker_summary <- function(sub, tracker, shift) {
  sub$week <- sub$odate -
    ((as.integer(format(sub$odate, "%u")) - 1L - shift) %% 7L)
  weekly <- aggregate(value ~ week, sub, function(v) mean(v > 0) * 100)
  names(weekly)[2L] <- "rate"
  counts <- as.data.frame(table(value = sub$value), stringsAsFactors = FALSE)
  names(counts) <- c("value", "n")
  counts$value <- as.integer(counts$value)
  by_wday <- aggregate(value ~ wday, sub, function(v) mean(v > 0) * 100)
  names(by_wday)[2L] <- "rate"
  summary_df <- data.frame(
    tracker = tracker,
    n_obs = nrow(sub),
    n_positive = sum(sub$value > 0),
    pct_positive = mean(sub$value > 0) * 100,
    stringsAsFactors = FALSE
  )
  list(
    trend = weekly,
    dist = counts,
    weekday = by_wday,
    summary = summary_df,
    is_binary = TRUE
  )
}

numeric_tracker_summary <- function(sub, tracker) {
  trend_df <- reset_rownames(sub[, c("odate", "value"), drop = FALSE])
  dist_df <- data.frame(value = sub$value)
  weekday_df <- reset_rownames(sub[, c("wday", "value"), drop = FALSE])
  qs <- stats::quantile(sub$value, c(0.25, 0.5, 0.75), na.rm = TRUE)
  summary_df <- data.frame(
    tracker = tracker,
    n_obs = nrow(sub),
    first = min(sub$odate),
    last = max(sub$odate),
    min = min(sub$value, na.rm = TRUE),
    max = max(sub$value, na.rm = TRUE),
    median = qs[[2L]],
    q25 = qs[[1L]],
    q75 = qs[[3L]],
    stringsAsFactors = FALSE
  )
  list(
    trend = trend_df,
    dist = dist_df,
    weekday = weekday_df,
    summary = summary_df,
    is_binary = FALSE
  )
}
