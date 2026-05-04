#' Stability calendar grid
#'
#' Daily Stability Score laid out as a wall-calendar grid (one row per
#' weekday, one column per ISO week). Days without a Stability Score are
#' kept as `NA` so the caller can render them as muted tiles.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param week_start Integer day the week starts on (1 = Monday, 7 = Sunday).
#'   Defaults to 1 (Monday), matching ISO 8601.
#'
#' @return A data frame with one row per day in the export's date range and
#'   columns:
#'   * `odate`      - Date
#'   * `value`      - mean Stability Score that day, or `NA`
#'   * `week_start` - Date of the first day of that week
#'   * `wday`       - ordered factor weekday label
#'   * `iso_week`   - integer ISO week number (1-53)
#'   * `iso_year`   - integer ISO year
#'   * `month`      - integer month (1-12)
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' head(stability_calendar(v))
#'
#' @export
stability_calendar <- function(visible, week_start = 1L) {
  require_visible(visible)
  obs <- visible$observations
  date_range <- range(obs$odate, na.rm = TRUE)
  all_days <- data.frame(
    odate = seq.Date(date_range[1L], date_range[2L], by = "day")
  )
  stab <- obs[obs$tracker == "Stability Score", , drop = FALSE]
  if (nrow(stab) > 0L) {
    daily <- aggregate(value ~ odate, stab, mean, na.rm = TRUE)
  } else {
    daily <- data.frame(odate = as.Date(character()), value = numeric())
  }
  grid <- merge(all_days, daily, by = "odate", all.x = TRUE)
  grid <- grid[order(grid$odate), , drop = FALSE]

  shift <- (week_start - 1L) %% 7L
  grid$week_start <- grid$odate -
    ((as.integer(format(grid$odate, "%u")) - 1L - shift) %% 7L)

  weekday_labels <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
  weekday_labels <- weekday_labels[((seq_len(7L) - 1L + shift) %% 7L) + 1L]
  grid$wday <- factor(
    weekday_labels[
      ((as.integer(format(grid$odate, "%u")) - 1L - shift) %% 7L) + 1L
    ],
    levels = weekday_labels,
    ordered = TRUE
  )
  grid$iso_week <- as.integer(format(grid$odate, "%V"))
  grid$iso_year <- as.integer(format(grid$odate, "%G"))
  grid$month <- as.integer(format(grid$odate, "%m"))
  rownames(grid) <- NULL
  grid
}
