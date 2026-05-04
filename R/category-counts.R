#' Tracker volume by category
#'
#' Counts observations per category. Funcap categories are excluded by
#' default since they are a separate questionnaire.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param exclude_funcap Whether to drop categories starting with `"Funcap"`.
#'
#' @return A data frame with columns `category` and `n`, sorted from most to
#'   least observations.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' category_counts(v)
#'
#' @export
category_counts <- function(visible, exclude_funcap = TRUE) {
  require_visible(visible)
  obs <- visible$observations
  if (exclude_funcap) {
    obs <- obs[!grepl("^Funcap", obs$category), , drop = FALSE]
  }
  out <- as.data.frame(table(category = obs$category), stringsAsFactors = FALSE)
  names(out) <- c("category", "n")
  out$category <- as.character(out$category)
  out <- out[order(out$n, decreasing = TRUE), , drop = FALSE]
  rownames(out) <- NULL
  out
}
