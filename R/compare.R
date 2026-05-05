#' Compare two trackers
#'
#' Returns the data needed to overlay two trackers on a shared timeline
#' (each rescaled to its own typical value via z-scoring) and a
#' cross-correlation function showing whether one tracker tends to lead
#' the other.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param a,b Tracker names. Must differ.
#' @param max_lag Maximum lag (in days) for the CCF. Defaults to 14.
#' @param min_pairs Minimum days with both trackers logged required.
#'   Defaults to 10.
#'
#' @return A list with elements:
#'   * `scaled`   - data frame `tracker`, `odate`, `value`, `z`
#'   * `paired`   - data frame of days where both trackers are non-missing,
#'     with one column per tracker
#'   * `r`        - Pearson correlation across `paired`
#'   * `n_paired` - integer
#'   * `ccf`      - data frame `lag`, `r` (cross-correlation values)
#'   * `best_lag` - row of `ccf` with the largest absolute `r`
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' cmp <- compare_trackers(v, "HR Variability", "Stability Score")
#' cmp$best_lag
#'
#' @export
compare_trackers <- function(visible, a, b, max_lag = 14L, min_pairs = 10L) {
  require_visible(visible)
  if (a == b) {
    cli::cli_abort("{.arg a} and {.arg b} must be different trackers.")
  }
  obs <- visible$observations
  validate_trackers_present(c(a, b), unique(obs$tracker))

  pair <- obs[obs$tracker %in% c(a, b) & !is.na(obs$value), , drop = FALSE]
  pair <- aggregate(value ~ tracker + odate, pair, mean)
  scaled <- z_score_long(pair)
  paired <- paired_complete(pair, c(a, b))

  if (nrow(paired) < min_pairs) {
    return(list(
      scaled = scaled,
      paired = paired,
      r = NA_real_,
      n_paired = nrow(paired),
      ccf = data.frame(lag = integer(), r = numeric()),
      best_lag = NULL
    ))
  }

  ccf_df <- compute_ccf(paired[[a]], paired[[b]], max_lag = max_lag)
  list(
    scaled = scaled,
    paired = paired,
    r = stats::cor(paired[[a]], paired[[b]], use = "complete.obs"),
    n_paired = nrow(paired),
    ccf = ccf_df,
    best_lag = reset_rownames(ccf_df[which.max(abs(ccf_df$r)), , drop = FALSE])
  )
}

#' Overlay several trackers on a shared timeline
#'
#' Aggregates each tracker to daily means and z-scores it against its own
#' typical value, so trackers on different scales can be plotted together.
#' For pairwise correlations or cross-correlation, use
#' [tracker_correlations()] or [compare_trackers()].
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Character vector of tracker names. Length must be at
#'   least 2 and all names must be unique.
#' @param window One of `"all"` (default) or `"recent"` (uses
#'   `visible$recent`).
#'
#' @return A list with elements:
#'   * `scaled`   - long data frame `tracker`, `odate`, `value`, `z`,
#'     ordered by tracker (in the order supplied) then date.
#'   * `paired`   - wide data frame restricted to days where every
#'     requested tracker is non-missing, with one column per tracker.
#'   * `n_paired` - integer row count of `paired`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' ov <- tracker_overlay(
#'   v,
#'   c("HR Variability", "Resting HR", "Stability Score")
#' )
#' head(ov$scaled)
#'
#' @export
tracker_overlay <- function(visible, trackers, window = c("all", "recent")) {
  require_visible(visible)
  if (length(trackers) < 2L) {
    cli::cli_abort("{.arg trackers} must contain at least two names.")
  }
  if (anyDuplicated(trackers) > 0L) {
    cli::cli_abort("{.arg trackers} must contain unique names.")
  }
  window <- match.arg(window)
  obs <- if (window == "recent") visible$recent else visible$observations
  validate_trackers_present(trackers, unique(obs$tracker))

  long <- obs[obs$tracker %in% trackers & !is.na(obs$value), , drop = FALSE]
  long <- aggregate(value ~ tracker + odate, long, mean)
  long$tracker <- factor(long$tracker, levels = trackers)
  scaled <- z_score_long(long)
  scaled <- reset_rownames(
    scaled[order(scaled$tracker, scaled$odate), , drop = FALSE]
  )
  paired <- paired_complete(long, trackers)

  list(
    scaled = scaled,
    paired = paired,
    n_paired = nrow(paired)
  )
}

validate_trackers_present <- function(requested, available) {
  missing_trackers <- setdiff(requested, available)
  if (length(missing_trackers) == 0L) {
    return(invisible())
  }
  cli::cli_abort(
    "No observations for tracker{?s}: {.val {missing_trackers}}."
  )
}

z_score_long <- function(df) {
  parts <- lapply(split(df, df$tracker), function(part) {
    part$z <- z_scale(part$value)
    part
  })
  reset_rownames(do.call(rbind, parts))
}

paired_complete <- function(long, trackers) {
  wide <- pivot_wider_simple(
    long,
    names_from = "tracker",
    values_from = "value"
  )
  wide[
    stats::complete.cases(wide[, trackers, drop = FALSE]),
    ,
    drop = FALSE
  ]
}

compute_ccf <- function(x, y, max_lag) {
  ccf_out <- stats::ccf(x, y, lag.max = max_lag, plot = FALSE)
  data.frame(
    lag = as.integer(ccf_out$lag),
    r = as.numeric(ccf_out$acf)
  )
}
