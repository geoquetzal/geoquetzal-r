# ---- Census data download helpers ----

#' @keywords internal
.check_parquet <- function() {
  if (!requireNamespace("nanoparquet", quietly = TRUE)) {
    stop(
      "El paquete 'nanoparquet' es necesario para leer datos del censo.\n",
      "Instale con: install.packages('nanoparquet')",
      call. = FALSE
    )
  }
}

#' @keywords internal
.download_census_parquet <- function(base_url, prefix, depto_code) {
  filename <- sprintf("%s_depto_%02d.parquet", prefix, depto_code)
  url <- sprintf("%s/%s", base_url, filename)
  depto_name <- .departamento_codes[as.character(depto_code)]
  message(sprintf("\u2b07  Descargando %s depto %02d (%s)...", prefix, depto_code, depto_name))
  .download_cached(url, filename)
}

#' @keywords internal
.load_census <- function(base_url, prefix, departamento = NULL, municipio = NULL) {
  .check_parquet()
  if (!is.null(municipio)) {
    resolved <- .resolve_municipio(municipio)
    codes <- resolved$depto_code
    muni_code <- resolved$code
  } else if (!is.null(departamento)) {
    resolved <- .resolve_departamento(departamento)
    codes <- resolved$code
    muni_code <- NULL
  } else {
    codes <- 1:22
    muni_code <- NULL
    if (length(codes) > 1) {
      message(sprintf("\u2b07  Descargando %s para los 22 departamentos...", prefix))
    }
  }

  frames <- lapply(codes, function(code) {
    path <- .download_census_parquet(base_url, prefix, code)
    nanoparquet::read_parquet(path)
  })
  df <- do.call(rbind, frames)

  if (length(codes) > 1) {
    message(sprintf("   \u2713 %s registros cargados", format(nrow(df), big.mark = ",")))
  }

  if (!is.null(muni_code)) {
    df <- df[df$MUNICIPIO == muni_code, ]
  }

  cat_df <- .get_catalogo()
  label_cols <- cat_df[, c("codigo_muni", "municipio", "departamento")]
  names(label_cols)[1] <- "MUNICIPIO"
  df <- merge(df, label_cols, by = "MUNICIPIO", all.x = TRUE)
  df
}

# ---- GitHub Release URLs ----

.URL_EMIGRACION       <- "https://github.com/geoquetzal/censo2018/releases/download/emigracion-v1.0/emigracion.parquet"
.URL_HOGARES          <- "https://github.com/geoquetzal/censo2018/releases/download/hogar-v1.0"
.URL_VIVIENDA         <- "https://github.com/geoquetzal/censo2018/releases/download/vivienda-v1.0"
.URL_PERSONAS         <- "https://github.com/geoquetzal/censo2018/releases/download/persona-v1.0"
.URL_LUGARES_POBLADOS_BASE <- "https://github.com/geoquetzal/censo2018/releases/download/lugares-poblados-v1.0"
.URL_LUGARES_POBLADOS_ALL  <- paste0(.URL_LUGARES_POBLADOS_BASE, "/lugares_poblados.parquet")

# =====================================================================
#  Emigracion
# =====================================================================

#' Load emigration microdata from INE Censo 2018
#'
#' Each row is one person who emigrated from a Guatemalan household.
#' Downloads a single Parquet file (~1.6 MB) on first call, then loads
#' from cache.
#'
#' @param departamento Character name or integer code. Accent-insensitive.
#' @param municipio Character name or integer code.
#' @return A data.frame with one row per emigrant (242,203 total).
#' @examples
#' \donttest{
#' emigracion()
#' emigracion(departamento = "Huehuetenango")
#' emigracion(municipio = "Antigua Guatemala")
#' }
#' @export
emigracion <- function(departamento = NULL, municipio = NULL) {
  .check_parquet()
  cached <- .download_cached(.URL_EMIGRACION, "emigracion.parquet")
  df <- nanoparquet::read_parquet(cached)

  if (!is.null(departamento)) {
    resolved <- .resolve_departamento(departamento)
    df <- df[df$DEPARTAMENTO == resolved$code, ]
  }

  if (!is.null(municipio)) {
    resolved <- .resolve_municipio(municipio)
    df <- df[df$MUNICIPIO == resolved$code, ]
  }

  cat_df <- .get_catalogo()
  label_cols <- cat_df[, c("codigo_muni", "municipio", "departamento")]
  names(label_cols)[1] <- "MUNICIPIO"
  df <- merge(df, label_cols, by = "MUNICIPIO", all.x = TRUE)
  df
}

# =====================================================================
#  Hogares
# =====================================================================

#' Load household microdata from INE Censo 2018
#'
#' Each row is one household. Downloads Parquet files from GitHub
#' (~1-7 MB per departamento).
#'
#' @param departamento Character name or integer code. Only downloads
#'   that departamento's file.
#' @param municipio Character name or integer code. Downloads the
#'   parent departamento's file.
#' @return A data.frame with one row per household (3,275,931 total).
#' @examples
#' \donttest{
#' hogares(departamento = "Sacatepequez")
#' hogares(municipio = "Antigua Guatemala")
#' hogares()
#' }
#' @export
hogares <- function(departamento = NULL, municipio = NULL) {
  .load_census(.URL_HOGARES, "hogar", departamento, municipio)
}

# =====================================================================
#  Viviendas  (v1.1: renamed from vivienda; old name kept as alias)
# =====================================================================

#' Load housing unit microdata from INE Censo 2018
#'
#' Each row is one housing unit. Downloads Parquet files from GitHub.
#'
#' @param departamento Character name or integer code.
#' @param municipio Character name or integer code.
#' @return A data.frame with one row per housing unit (~3,300,000 total).
#' @examples
#' \donttest{
#' viviendas(departamento = "Huehuetenango")
#' viviendas(municipio = "Antigua Guatemala")
#' }
#' @export
viviendas <- function(departamento = NULL, municipio = NULL) {
  .load_census(.URL_VIVIENDA, "vivienda", departamento, municipio)
}

#' @rdname viviendas
#' @export
vivienda <- viviendas

# =====================================================================
#  Personas
# =====================================================================

#' Load person-level microdata from INE Censo 2018
#'
#' Each row is one person. Downloads Parquet files from GitHub
#' (~8-30 MB per departamento, ~333 MB total).
#'
#' @param departamento Character name or integer code.
#' @param municipio Character name or integer code.
#' @return A data.frame with one row per person (14,901,286 total).
#' @examples
#' \donttest{
#' personas(departamento = "Sacatepequez")
#' personas(municipio = "Antigua Guatemala")
#' }
#' @export
personas <- function(departamento = NULL, municipio = NULL) {
  .load_census(.URL_PERSONAS, "persona", departamento, municipio)
}

# =====================================================================
#  Lugares Poblados  (v1.1: new)
# =====================================================================

#' Load pre-aggregated lugar poblado indicators from INE Censo 2018
#'
#' Returns one row per lugar poblado (sub-municipal locality) with
#' pre-computed counts and averages for demographics, ethnicity,
#' language, education, disability, employment, housing, and services.
#' Downloads a single Parquet file from GitHub Releases and caches it.
#'
#' There are 20,254 lugares poblados across Guatemala. This is the first
#' sub-municipal census dataset available for Guatemala.
#'
#' Columns represent raw counts, not percentages. Use the appropriate
#' denominator for your research question. Columns ending in `_nulo`
#' contain non-response counts for response rate estimation.
#'
#' @param departamento Character name or integer code. Filters after
#'   downloading the full file.
#' @param municipio Character name or integer code.
#' @param lugar_poblado Integer. 6-digit lugar poblado code (e.g. \code{301001}).
#'   Returns a single-row data.frame when matched.
#' @return A data.frame with one row per lugar poblado. Use
#'   `names(lugares_poblados())` to see all 200+ column names.
#' @note Lugares poblados with codes ending in `999` (e.g. `102999`)
#'   represent unnamed informal settlements ("Otros Lugares Poblados")
#'   with `NULL` coordinates. They are included in the data but cannot
#'   be mapped. See `voronoi_lugares_poblados()` for polygon geometry.
#' @examples
#' \donttest{
#' # All 20,254 lugares poblados
#' df <- lugares_poblados()
#'
#' # Filter by departamento
#' df <- lugares_poblados(departamento = "Sacatepequez")
#'
#' # Filter by municipio
#' df <- lugares_poblados(municipio = "Antigua Guatemala")
#' df <- lugares_poblados(lugar_poblado = 301001L)
#'
#' # Compute % of households with internet
#' df <- lugares_poblados(municipio = "Antigua Guatemala")
#' df$pct_internet <- df$pch9_i_si / (df$pch9_i_si + df$pch9_i_no) * 100
#'
#' # Explore column descriptions
#' describe_lugares_poblados("pcp12_maya")
#' }
#' @seealso [voronoi_lugares_poblados()] for polygon geometry,
#'   [describe_lugares_poblados()] for column descriptions.
#' @export
lugares_poblados <- function(departamento = NULL, municipio = NULL, lugar_poblado = NULL) {
  .check_parquet()

  # Resolve codes before downloading so we fetch only what's needed
  depto_code <- NULL
  muni_code  <- NULL

  if (!is.null(municipio)) {
    resolved   <- .resolve_municipio(municipio)
    depto_code <- resolved$depto_code
    muni_code  <- resolved$code
  } else if (!is.null(departamento)) {
    resolved   <- .resolve_departamento(departamento)
    depto_code <- resolved$code
  }

  # Download: single-departamento file when possible, full file otherwise
  if (!is.null(depto_code)) {
    filename <- sprintf("lugares_poblados_depto_%02d.parquet", depto_code)
    url      <- sprintf("%s/%s", .URL_LUGARES_POBLADOS_BASE, filename)
    depto_name <- .departamento_codes[as.character(depto_code)]
    message(sprintf("\u2b07  Descargando lugares poblados depto %02d (%s)...", depto_code, depto_name))
    cached <- .download_cached(url, filename)
  } else {
    message("\u2b07  Descargando lugares poblados (todos los departamentos)...")
    cached <- .download_cached(.URL_LUGARES_POBLADOS_ALL, "lugares_poblados.parquet")
  }

  df <- nanoparquet::read_parquet(cached)
  message(sprintf("   \u2713 %s lugares poblados cargados", format(nrow(df), big.mark = ",")))

  # Filter by municipio if specified (departamento already narrowed by file)
  if (!is.null(muni_code)) {
    df <- df[df$municipio == muni_code, ]
  }

  if (!is.null(lugar_poblado)) {
    df <- df[df$lugar_poblado == as.integer(lugar_poblado), ]
  }

  df
}
