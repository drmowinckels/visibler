#' Wide cross-tracker matrix
#'
#' Builds a wide numeric matrix with one row per date and one column per
#' "category - tracker" pair, used by analyses that need cross-tracker
#' comparisons (correlations, daily burden, anomaly detection).
#'
#' Funcap categories are excluded by default since they are a separate
#' questionnaire whose scale is not comparable. Sparse or constant columns
#' (fewer than `min_obs` non-missing values, or zero variance) are dropped.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param min_obs Minimum non-missing observations a column must have to be
#'   retained. Defaults to 6.
#' @param exclude_funcap Whether to drop categories starting with `"Funcap"`.
#'
#' @return A numeric matrix with date rownames (`as.character(<Date>)`).
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' dim(visible_matrix(v))
#'
#' @export
visible_matrix <- function(visible, min_obs = 6L, exclude_funcap = TRUE) {
  require_visible(visible)
  obs <- visible$observations
  if (exclude_funcap) {
    obs <- obs[!grepl("^Funcap", obs$category), , drop = FALSE]
  }
  if (nrow(obs) == 0L) {
    return(matrix(numeric(), nrow = 0L, ncol = 0L))
  }
  daily <- aggregate(
    value ~ odate + category + tracker,
    obs,
    function(v) mean(v, na.rm = TRUE),
    na.action = stats::na.pass
  )
  daily$var <- paste(daily$category, daily$tracker, sep = " - ")
  wide <- pivot_wider_simple(
    daily[, c("odate", "var", "value")],
    names_from = "var",
    values_from = "value"
  )
  wide <- wide[order(wide$odate), , drop = FALSE]
  mat <- as.matrix(wide[, -1L, drop = FALSE])
  rownames(mat) <- as.character(wide$odate)

  keep <- apply(mat, 2L, function(x) {
    n_obs <- sum(!is.na(x))
    n_obs >= min_obs && stats::var(x, na.rm = TRUE) > 0
  })
  mat[, keep, drop = FALSE]
}
