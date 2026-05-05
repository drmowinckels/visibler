#' Detect change points in core trackers
#'
#' Scans the daily mean series for each requested tracker for moments where
#' the typical value clearly stepped up or down, using
#' [changepoint::cpt.mean()] with the BinSeg method. The number of
#' breakpoints considered scales with the dataset's span.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Character vector of tracker names to scan. Defaults to
#'   the three core measurements used in the Visible Explorer.
#' @param max_breaks Maximum number of change points to consider per
#'   tracker. If `NULL` (default), scales between 2 and 6 with the dataset
#'   span (~2 per year of data).
#' @param min_obs Minimum number of non-missing daily values required to
#'   run change-point detection on a tracker. Defaults to 20.
#'
#' @return A data frame with one row per detected change point and columns
#'   `tracker`, `odate`, `value` (the daily mean on that date). Empty data
#'   frame if no change points are detected.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' detect_change_points(v)
#'
#' @export
detect_change_points <- function(
  visible,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  max_breaks = NULL,
  min_obs = 20L
) {
  require_visible(visible)
  obs <- visible$observations
  obs <- obs[obs$tracker %in% trackers & !is.na(obs$value), , drop = FALSE]
  if (nrow(obs) == 0L) {
    return(empty_change_points())
  }

  if (is.null(max_breaks)) {
    max_breaks <- max(
      2L,
      min(6L, as.integer(round(visible$span_days / 365 * 2)))
    )
  }

  daily <- aggregate(value ~ tracker + odate, obs, mean)
  daily <- daily[order(daily$tracker, daily$odate), , drop = FALSE]

  parts <- lapply(split(daily, daily$tracker), function(df) {
    if (nrow(df) < min_obs) {
      return(NULL)
    }
    Q <- min(max_breaks, max(1L, nrow(df) %/% 2L - 1L))
    cp <- tryCatch(
      suppressWarnings(
        changepoint::cpt.mean(
          df$value,
          method = "BinSeg",
          Q = Q,
          penalty = "BIC"
        )
      ),
      error = function(e) NULL
    )
    if (is.null(cp)) {
      return(NULL)
    }
    idx <- changepoint::cpts(cp)
    if (length(idx) == 0L) {
      return(NULL)
    }
    data.frame(
      tracker = df$tracker[1L],
      odate = df$odate[idx],
      value = df$value[idx],
      stringsAsFactors = FALSE
    )
  })
  parts <- parts[!vapply(parts, is.null, logical(1L))]
  if (length(parts) == 0L) {
    return(empty_change_points())
  }
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

empty_change_points <- function() {
  data.frame(
    tracker = character(),
    odate = as.Date(character()),
    value = numeric(),
    stringsAsFactors = FALSE
  )
}
