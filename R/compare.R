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
    stop("`a` and `b` must be different trackers.", call. = FALSE)
  }
  obs <- visible$observations
  available <- intersect(c(a, b), unique(obs$tracker))
  missing_trackers <- setdiff(c(a, b), available)
  if (length(missing_trackers) > 0L) {
    stop(
      sprintf(
        "No observations for tracker(s): %s.",
        paste(sQuote(missing_trackers), collapse = ", ")
      ),
      call. = FALSE
    )
  }
  pair <- obs[obs$tracker %in% c(a, b) & !is.na(obs$value), , drop = FALSE]
  pair <- aggregate(value ~ tracker + odate, pair, mean)

  scaled_parts <- lapply(split(pair, pair$tracker), function(df) {
    mu <- mean(df$value, na.rm = TRUE)
    sigma <- stats::sd(df$value, na.rm = TRUE)
    df$z <- if (is.na(sigma) || sigma == 0) {
      rep(0, nrow(df))
    } else {
      (df$value - mu) / sigma
    }
    df
  })
  scaled <- do.call(rbind, scaled_parts)
  rownames(scaled) <- NULL

  wide <- as.data.frame(tidyr::pivot_wider(
    pair,
    names_from = "tracker",
    values_from = "value"
  ))
  paired <- wide[
    stats::complete.cases(wide[, c(a, b), drop = FALSE]),
    ,
    drop = FALSE
  ]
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

  r_pearson <- stats::cor(paired[[a]], paired[[b]], use = "complete.obs")
  ccf_out <- stats::ccf(
    paired[[a]],
    paired[[b]],
    lag.max = max_lag,
    plot = FALSE
  )
  ccf_df <- data.frame(
    lag = as.integer(ccf_out$lag),
    r = as.numeric(ccf_out$acf)
  )
  best <- ccf_df[which.max(abs(ccf_df$r)), , drop = FALSE]
  rownames(best) <- NULL
  list(
    scaled = scaled,
    paired = paired,
    r = r_pearson,
    n_paired = nrow(paired),
    ccf = ccf_df,
    best_lag = best
  )
}
