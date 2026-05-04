#' Best and hardest stretches of stability
#'
#' Identifies the longest runs of days where smoothed Stability Score sits
#' clearly above ("most stable") or below ("hardest") its overall median.
#'
#' Daily Stability Score values are gap-filled to a continuous date sequence
#' and smoothed with a 7-day centred mean (requiring at least four
#' non-missing values per window). A run is flagged when the smoothed value
#' is more than `margin` units away from the median.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param margin Numeric distance from the median required to flag a day as
#'   above or below. Defaults to 0.25 (~5 percent of the 1-5 scale).
#' @param min_days Minimum number of Stability Score observations required
#'   to compute stretches. Defaults to 21.
#'
#' @return A list with elements `best`, `worst` (each `NULL` or the result
#'   of [longest_run()]), `median` (the overall smoothed median), and
#'   `margin`. If too few observations are available, `best` and `worst`
#'   are `NULL` and `median` is `NA_real_`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' stability_stretches(v)
#'
#' @export
stability_stretches <- function(visible, margin = 0.25, min_days = 21L) {
  require_visible(visible)
  obs <- visible$observations
  stab <- obs[
    obs$tracker == "Stability Score" & !is.na(obs$value),
    ,
    drop = FALSE
  ]
  empty <- list(best = NULL, worst = NULL, median = NA_real_, margin = margin)
  if (nrow(stab) < min_days) {
    return(empty)
  }

  daily <- aggregate(value ~ odate, stab, mean)
  full <- merge(
    data.frame(odate = seq.Date(min(daily$odate), max(daily$odate), by = 1L)),
    daily,
    by = "odate",
    all.x = TRUE
  )
  full <- full[order(full$odate), , drop = FALSE]

  half <- 3L
  n <- nrow(full)
  smoothed <- rep(NA_real_, n)
  for (i in seq_len(n)) {
    lo <- max(1L, i - half)
    hi <- min(n, i + half)
    window <- full$value[lo:hi]
    if (sum(!is.na(window)) >= 4L) {
      smoothed[i] <- mean(window, na.rm = TRUE)
    }
  }

  med <- stats::median(smoothed, na.rm = TRUE)
  if (is.na(med)) {
    return(empty)
  }
  above <- !is.na(smoothed) & smoothed > med + margin
  below <- !is.na(smoothed) & smoothed < med - margin

  list(
    best = longest_run(above, full$odate, smoothed),
    worst = longest_run(below, full$odate, smoothed),
    median = med,
    margin = margin
  )
}
