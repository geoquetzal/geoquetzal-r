# ---- Cache directory management ----

#' Get the cache directory for geoquetzal downloads
#'
#' Returns the path to the cache directory, creating it if needed.
#' Census microdata and GADM boundaries are cached here after first download.
#'
#' @return Character path to cache directory.
#' @export
gq_cache_dir <- function() {
  if (!is.null(.gq_env$cache_dir)) {
    dir.create(.gq_env$cache_dir, recursive = TRUE, showWarnings = FALSE)
    return(.gq_env$cache_dir)
  }
  cache <- tools::R_user_dir("geoquetzal", which = "cache")
  dir.create(cache, recursive = TRUE, showWarnings = FALSE)
  cache
}

#' Set the cache directory
#'
#' @param path Character path. Use `NULL` to reset to default.
#' @return The path (invisibly).
#' @export
gq_set_cache <- function(path = NULL) {
  .gq_env$cache_dir <- path
  invisible(path)
}

#' Clear cached downloads
#'
#' Deletes all cached files (Parquet, GeoJSON). Bundled data is not affected.
#'
#' @return Integer number of files removed.
#' @export
gq_clear_cache <- function() {
  cache <- gq_cache_dir()
  files <- list.files(cache, full.names = TRUE)
  files <- files[file.info(files)$isdir == FALSE]
  file.remove(files)
  message(sprintf("Eliminados %d archivos del cach\u00e9.", length(files)))
  invisible(length(files))
}

# ---- Download helper ----

#' @keywords internal
.download_cached <- function(url, filename) {
  cache <- gq_cache_dir()
  cached <- file.path(cache, filename)

  if (file.exists(cached)) {
    return(cached)
  }

  message(sprintf("\u2b07  Descargando %s...", filename))
  tmp <- tempfile()
  tryCatch(
    {
      curl::curl_download(url, tmp, quiet = TRUE)
      file.copy(tmp, cached)
      file.remove(tmp)
      size_mb <- file.info(cached)$size / 1024 / 1024
      message(sprintf("   \u2713 %.1f MB descargados", size_mb))
    },
    error = function(e) {
      stop(sprintf(
        "No se pudo descargar de %s.\nVerifique su conexi\u00f3n a internet.\nError: %s",
        url, conditionMessage(e)
      ))
    }
  )

  cached
}
