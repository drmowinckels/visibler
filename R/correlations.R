#' Correlation matrix of trackers
#'
#' Computes the pairwise correlation matrix across columns of a tracker
#' matrix using pairwise complete observations. Optionally re-orders the
#' matrix so that similarly-behaving trackers sit near each other (using
#' `1 - |r|` as a distance and average-linkage hierarchical clustering).
#'
#' @param mat Numeric matrix from [visible_matrix()].
#' @param reorder Whether to re-order rows and columns by clustering.
#' @param method Correlation method (`"pearson"`, `"spearman"`, or
#'   `"kendall"`). Defaults to `"pearson"`.
#'
#' @return A numeric matrix of correlations with the same dimnames as
#'   `mat`, possibly reordered. The diagonal is set to `NA` so the caller
#'   can locate strongest off-diagonal pairs with `which.max()` /
#'   `which.min()`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 3L) tracker_correlations(m)[1:3, 1:3]
#'
#' @export
tracker_correlations <- function(mat, reorder = TRUE, method = "pearson") {
  if (!is.matrix(mat) || ncol(mat) < 2L) {
    cli::cli_abort("{.arg mat} must be a matrix with at least two columns.")
  }
  cm <- pairwise_cor_trim(mat, method = method)
  if (ncol(cm) < 2L) {
    cli::cli_abort("Fewer than two columns share enough overlap to correlate.")
  }
  if (isTRUE(reorder) && ncol(cm) >= 3L) {
    d <- stats::as.dist(1 - abs(cm))
    ord <- stats::hclust(d, method = "average")$order
    cm <- cm[ord, ord, drop = FALSE]
  }
  diag(cm) <- NA_real_
  cm
}

pairwise_cor_trim <- function(mat, method = "pearson") {
  cm <- suppressWarnings(
    stats::cor(mat, use = "pairwise.complete.obs", method = method)
  )
  off_diag <- row(cm) != col(cm)
  off_diag_all_na <- colSums(is.na(cm) & off_diag) == ncol(cm) - 1L
  if (any(off_diag_all_na)) {
    cli::cli_warn(
      "Dropped {sum(off_diag_all_na)} tracker{?s} with no overlap to others: \\
       {.val {colnames(mat)[off_diag_all_na]}}."
    )
    cm <- cm[!off_diag_all_na, !off_diag_all_na, drop = FALSE]
  }
  remaining_na <- is.na(cm) & row(cm) != col(cm)
  if (any(remaining_na)) {
    cli::cli_warn(
      "{sum(remaining_na) %/% 2L} tracker pair{?s} lacked overlap; \\
       treating as r = 0 for clustering."
    )
    cm[remaining_na] <- 0
  }
  cm
}

#' Hierarchical clustering of trackers
#'
#' Wraps [stats::hclust()] over `1 - |r|` to give a tree of trackers that
#' move similarly. Returns the bare hclust object so the caller can render
#' it with their dendrogram tool of choice.
#'
#' @inheritParams tracker_correlations
#' @param hclust_method Linkage method passed to [stats::hclust()].
#'   Defaults to `"ward.D2"`.
#'
#' @return An `hclust` object.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 3L) cluster_trackers(m)
#'
#' @export
cluster_trackers <- function(
  mat,
  method = "pearson",
  hclust_method = "ward.D2"
) {
  if (!is.matrix(mat) || ncol(mat) < 3L) {
    cli::cli_abort("{.arg mat} must be a matrix with at least three columns.")
  }
  cm <- pairwise_cor_trim(mat, method = method)
  if (ncol(cm) < 3L) {
    cli::cli_abort("Fewer than three columns share enough overlap to cluster.")
  }
  d <- stats::as.dist(1 - abs(cm))
  stats::hclust(d, method = hclust_method)
}
