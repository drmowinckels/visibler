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
  paired <- paired_complete(pair, a, b)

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

paired_complete <- function(pair, a, b) {
  wide <- pivot_wider_simple(
    pair,
    names_from = "tracker",
    values_from = "value"
  )
  wide[
    stats::complete.cases(wide[, c(a, b), drop = FALSE]),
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
