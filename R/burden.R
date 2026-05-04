#' Daily symptom burden
#'
#' Reduces every day to a single number: the mean z-score across all
#' available trackers in `mat`. Positive values mean a worse-than-typical
#' day across many trackers; negative values mean an easier one.
#'
#' Days with too few logged trackers are excluded.
#'
#' @param mat Numeric matrix from [visible_matrix()].
#' @param min_logged Minimum number of trackers that must be present on a
#'   day for it to be scored. Defaults to 5.
#'
#' @return A data frame with columns `odate` (Date), `burden` (numeric mean
#'   z-score) and `n_logged` (integer trackers contributing). Empty data
#'   frame if no day meets `min_logged`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 5L) head(daily_burden(m))
#'
#' @export
daily_burden <- function(mat, min_logged = 5L) {
  if (!is.matrix(mat) || ncol(mat) == 0L) {
    return(empty_burden())
  }
  z <- z_scale_columns(mat)
  out <- data.frame(
    odate = as.Date(rownames(mat)),
    burden = rowMeans(z, na.rm = TRUE),
    n_logged = rowSums(!is.na(mat))
  )
  out <- out[out$n_logged >= min_logged, , drop = FALSE]
  rownames(out) <- NULL
  out
}

z_scale_columns <- function(mat) {
  mu <- colMeans(mat, na.rm = TRUE)
  sigma <- apply(mat, 2L, stats::sd, na.rm = TRUE)
  sigma[is.na(sigma) | sigma == 0] <- 1
  sweep(sweep(mat, 2L, mu, "-"), 2L, sigma, "/")
}

empty_burden <- function() {
  data.frame(
    odate = as.Date(character()),
    burden = numeric(),
    n_logged = integer()
  )
}
