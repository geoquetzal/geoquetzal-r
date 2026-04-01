# ---- Departamento codes (INE standard) ----

.departamento_codes <- c(
  `1` = "Guatemala", `2` = "El Progreso", `3` = "Sacatep\u00e9quez",

  `4` = "Chimaltenango", `5` = "Escuintla", `6` = "Santa Rosa",
  `7` = "Solol\u00e1", `8` = "Totonicap\u00e1n", `9` = "Quetzaltenango",
  `10` = "Suchitep\u00e9quez", `11` = "Retalhuleu", `12` = "San Marcos",
  `13` = "Huehuetenango", `14` = "Quich\u00e9", `15` = "Baja Verapaz",
  `16` = "Alta Verapaz", `17` = "Pet\u00e9n", `18` = "Izabal",
  `19` = "Zacapa", `20` = "Chiquimula", `21` = "Jalapa", `22` = "Jutiapa"
)

# ---- Administrative regions ----

.regiones <- list(
  "I - Metropolitana" = "Guatemala",
  "II - Norte" = c("Alta Verapaz", "Baja Verapaz"),
  "III - Nororiente" = c("Chiquimula", "El Progreso", "Izabal", "Zacapa"),
  "IV - Suroriente" = c("Jalapa", "Jutiapa", "Santa Rosa"),
  "V - Central" = c("Chimaltenango", "Escuintla", "Sacatep\u00e9quez"),
  "VI - Suroccidente" = c(
    "Quetzaltenango", "Retalhuleu", "San Marcos",
    "Solol\u00e1", "Suchitep\u00e9quez", "Totonicap\u00e1n"
  ),
  "VII - Noroccidente" = c("Huehuetenango", "Quich\u00e9"),
  "VIII - Pet\u00e9n" = "Pet\u00e9n"
)

# ---- Municipio catalogue ----

#' @keywords internal
.get_catalogo <- function() {
  if (is.null(.gq_env$catalogo)) {
    path <- system.file("extdata", "catalogo_municipios.csv", package = "geoquetzal")
    .gq_env$catalogo <- utils::read.csv(path, stringsAsFactors = FALSE)
  }
  .gq_env$catalogo
}

# ---- Name normalisation ----

#' Normalize a name for fuzzy matching (lowercase, strip accents)
#' @keywords internal
.normalize_name <- function(name) {
  name <- trimws(tolower(name))
  stringi::stri_trans_general(name, "Latin-ASCII")
}

# ---- Departamento resolution ----

#' Resolve a departamento name or code to (code, name)
#' @param value Character name or integer code (1-22). Accent-insensitive.
#' @return Named list with `code` and `name`.
#' @keywords internal
.resolve_departamento <- function(value) {
  # Try numeric
  if (is.numeric(value)) {
    code <- as.integer(value)
    if (as.character(code) %in% names(.departamento_codes)) {
      return(list(code = code, name = .departamento_codes[as.character(code)]))
    }
    stop(sprintf("C\u00f3digo de departamento %d no v\u00e1lido (1-22).", code))
  }

  # Try string as numeric
  code <- suppressWarnings(as.integer(value))
  if (!is.na(code) && as.character(code) %in% names(.departamento_codes)) {
    return(list(code = code, name = .departamento_codes[as.character(code)]))
  }

  # Try name match (normalized)
  norm <- .normalize_name(value)
  for (i in seq_along(.departamento_codes)) {
    if (.normalize_name(.departamento_codes[i]) == norm) {
      code <- as.integer(names(.departamento_codes)[i])
      return(list(code = code, name = .departamento_codes[i]))
    }
  }

  # Try partial match
  for (i in seq_along(.departamento_codes)) {
    canon <- .normalize_name(.departamento_codes[i])
    if (grepl(norm, canon, fixed = TRUE) || grepl(canon, norm, fixed = TRUE)) {
      code <- as.integer(names(.departamento_codes)[i])
      return(list(code = code, name = .departamento_codes[i]))
    }
  }

  stop(sprintf("Departamento '%s' no encontrado.", value))
}

# ---- Municipio resolution ----

#' Resolve a municipio name or code to (code, name, depto_code, depto_name)
#' @param value Character name or integer code (e.g. 301).
#' @return Named list with `code`, `name`, `depto_code`, `depto_name`.
#' @keywords internal
.resolve_municipio <- function(value) {
  cat_df <- .get_catalogo()

  # Try numeric
  code <- suppressWarnings(as.integer(value))
  if (!is.na(code)) {
    row <- cat_df[cat_df$codigo_muni == code, ]
    if (nrow(row) == 1) {
      return(list(
        code = row$codigo_muni,
        name = row$municipio,
        depto_code = row$codigo_depto,
        depto_name = row$departamento
      ))
    }
  }

  # Try name match (normalized)
  if (is.character(value)) {
    norm <- .normalize_name(value)
    cat_norm <- sapply(cat_df$municipio, .normalize_name)

    # Exact
    mask <- cat_norm == norm
    if (sum(mask) == 1) {
      row <- cat_df[mask, ]
      return(list(
        code = row$codigo_muni,
        name = row$municipio,
        depto_code = row$codigo_depto,
        depto_name = row$departamento
      ))
    }

    # Partial
    mask <- grepl(norm, cat_norm, fixed = TRUE)
    if (sum(mask) == 1) {
      row <- cat_df[mask, ]
      return(list(
        code = row$codigo_muni,
        name = row$municipio,
        depto_code = row$codigo_depto,
        depto_name = row$departamento
      ))
    } else if (sum(mask) > 1) {
      matches <- cat_df[mask, c("codigo_muni", "municipio", "departamento")]
      stop(sprintf(
        "Municipio '%s' es ambiguo. Coincidencias:\n%s\nUse el c\u00f3digo para ser m\u00e1s espec\u00edfico.",
        value, paste(utils::capture.output(print(matches, row.names = FALSE)), collapse = "\n")
      ))
    }
  }

  stop(sprintf("Municipio '%s' no encontrado.", value))
}
