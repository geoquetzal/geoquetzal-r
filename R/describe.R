# ---- Variable metadata ----

.vars_emigracion <- data.frame(
  variable = c("DEPARTAMENTO", "MUNICIPIO", "COD_MUNICIPIO", "ZONA", "AREA",
               "NUM_VIVIENDA", "NUM_HOGAR", "ID_EMIGRACION", "PEI3", "PEI4", "PEI5"),
  etiqueta = c("Departamento", "Municipio", "C\u00f3digo de municipio",
               "Zona", "\u00c1rea", "N\u00famero de vivienda",
               "N\u00famero del hogar", "N\u00famero del emigrante",
               "Sexo de la persona que se fue",
               "Edad cuando se fue", "A\u00f1o en que se fue"),
  tipo = c("geogr\u00e1fica", "geogr\u00e1fica", "geogr\u00e1fica",
           "geogr\u00e1fica", "geogr\u00e1fica", "identificador",
           "identificador", "identificador",
           "demogr\u00e1fica", "demogr\u00e1fica", "demogr\u00e1fica"),
  stringsAsFactors = FALSE
)

.vals_emigracion <- list(
  AREA = c(`1` = "Urbano", `2` = "Rural"),
  PEI3 = c(`1` = "Hombre", `2` = "Mujer"),
  PEI4 = "Edad en a\u00f1os (num\u00e9rico)",
  PEI5 = "A\u00f1o (9999 = no sabe / no responde)"
)

.vars_hogares <- data.frame(
  variable = c("DEPARTAMENTO", "MUNICIPIO", "COD_MUNICIPIO", "ZONA", "AREA",
               "NUM_VIVIENDA", "NUM_HOGAR",
               "PCH1", "PCH2", "PCH3", "PCH4", "PCH5", "PCH6", "PCH7", "PCH8",
               "PCH9_A", "PCH9_B", "PCH9_C", "PCH9_D", "PCH9_E", "PCH9_F",
               "PCH9_G", "PCH9_H", "PCH9_I", "PCH9_J", "PCH9_K", "PCH9_L", "PCH9_M",
               "PCH10", "PCH11", "PCH12", "PCH13", "PCH14", "PCH15",
               "PEI1", "PEI2", "PEI2_E"),
  etiqueta = c("Departamento", "Municipio", "C\u00f3digo de municipio", "Zona", "\u00c1rea",
               "N\u00famero de vivienda", "N\u00famero del hogar",
               "Tenencia de la vivienda", "Propietario(a)", "Decisiones del hogar",
               "Fuente de agua", "Servicio sanitario", "Uso del sanitario",
               "Aguas grises", "Alumbrado",
               "Radio", "Estufa", "Televisor", "Cable", "Refrigeradora",
               "Tanque de agua", "Lavadora", "Computadora", "Internet",
               "Temazcal/Tuj", "Agua caliente", "Moto", "Carro",
               "Manejo de basura", "Cuartos", "Dormitorios",
               "Cuarto para cocinar", "Combustible para cocinar",
               "Recibe remesas", "Emigrante en el hogar",
               "Total emigrantes", "Emigrantes con datos"),
  tipo = c(rep("geogr\u00e1fica", 5), rep("identificador", 2),
           rep("vivienda", 3), rep("servicios", 5),
           rep("equipamiento", 13),
           "servicios", rep("vivienda", 3), "servicios",
           "econ\u00f3mica", rep("migraci\u00f3n", 3)),
  stringsAsFactors = FALSE
)

.vals_hogares <- list(
  AREA   = c(`1` = "Urbano", `2` = "Rural"),
  PCH4   = c(`1` = "Tuber\u00eda red dentro", `2` = "Tuber\u00eda fuera",
             `3` = "Chorro p\u00fablico", `4` = "Pozo", `5` = "Lluvia",
             `6` = "R\u00edo", `7` = "Lago", `8` = "Manantial",
             `9` = "Cami\u00f3n/tonel", `10` = "Otro"),
  PCH8   = c(`1` = "Red el\u00e9ctrica", `2` = "Panel solar/e\u00f3lico",
             `3` = "Gas corriente", `4` = "Candela", `5` = "Otro"),
  PCH14  = c(`1` = "Gas propano", `2` = "Le\u00f1a", `3` = "Electricidad",
             `4` = "Carb\u00f3n", `5` = "Gas corriente", `6` = "Otra", `7` = "No cocina"),
  PCH15  = c(`1` = "S\u00ed", `2` = "No"),
  PCH9_A = c(`1` = "S\u00ed", `2` = "No"),
  PCH9_H = c(`1` = "S\u00ed", `2` = "No"),
  PCH9_I = c(`1` = "S\u00ed", `2` = "No")
)

.vars_vivienda <- data.frame(
  variable = c("DEPARTAMENTO", "MUNICIPIO", "COD_MUNICIPIO", "ZONA", "AREA",
               "NUM_VIVIENDA", "PCV1", "PCV2", "PCV3", "PCV4", "PCV5"),
  etiqueta = c("Departamento", "Municipio", "C\u00f3digo de municipio", "Zona", "\u00c1rea",
               "N\u00famero de vivienda", "Tipo de vivienda",
               "Material de paredes", "Material del techo",
               "Estado de la vivienda", "Material del piso"),
  tipo = c(rep("geogr\u00e1fica", 5), "identificador", rep("vivienda", 5)),
  stringsAsFactors = FALSE
)

.vals_vivienda <- list(
  AREA = c(`1` = "Urbano", `2` = "Rural"),
  PCV2 = c(`1` = "Ladrillo", `2` = "Block", `3` = "Concreto",
           `4` = "Adobe", `5` = "Madera", `6` = "L\u00e1mina",
           `7` = "Bajareque", `8` = "Lepa/palo/ca\u00f1a",
           `9` = "Otro")
)

.vars_personas <- data.frame(
  variable = c("DEPARTAMENTO", "MUNICIPIO", "COD_MUNICIPIO", "ZONA", "AREA",
               "NUM_VIVIENDA", "NUM_HOGAR", "ID_PERSONA",
               "PCP6", "PCP7", "PCP12", "PCP13", "PCP15",
               "PCP17_A", "PCP22", "PCP26_A", "PCP26_B", "PCP26_C",
               "PCP27", "PCP34"),
  etiqueta = c("Departamento", "Municipio", "C\u00f3digo de municipio", "Zona", "\u00c1rea",
               "N\u00famero de vivienda", "N\u00famero del hogar", "ID persona",
               "Sexo", "Edad", "Autoidentificaci\u00f3n \u00e9tnica",
               "Comunidad ling\u00fc\u00edstica maya", "Lengua materna",
               "Nivel de escolaridad", "Alfabetismo",
               "Usa celular", "Usa computadora", "Usa internet",
               "Situaci\u00f3n laboral", "Estado civil"),
  tipo = c(rep("geogr\u00e1fica", 5), rep("identificador", 3),
           rep("demogr\u00e1fica", 5), rep("educaci\u00f3n", 2),
           rep("tecnolog\u00eda", 3), "econ\u00f3mica", "demogr\u00e1fica"),
  stringsAsFactors = FALSE
)

.vals_personas <- list(
  AREA    = c(`1` = "Urbano", `2` = "Rural"),
  PCP6    = c(`1` = "Hombre", `2` = "Mujer"),
  PCP12   = c(`1` = "Maya", `2` = "Gar\u00edfuna", `3` = "Xinka",
              `4` = "Afrodescendiente", `5` = "Ladino(a)", `6` = "Extranjero(a)"),
  PCP22   = c(`1` = "S\u00ed", `2` = "No"),
  PCP26_A = c(`1` = "S\u00ed", `2` = "No"),
  PCP26_B = c(`1` = "S\u00ed", `2` = "No"),
  PCP26_C = c(`1` = "S\u00ed", `2` = "No")
)

# Key columns in the lugares_poblados dataset.
# Full list: names(lugares_poblados())
.vars_lugares_poblados <- data.frame(
  variable = c(
    # Geographic
    "departamento", "municipio", "lugar_poblado", "nombre", "area", "longitud", "lat",
    # Scalars from persona
    "poblacion_total", "pea_total", "pei_total",
    "aneduca_promedio", "pcp37_promedio_mujeres",
    # Scalars from hogar
    "pch11_promedio_cuartos", "pch12_promedio_dormitorios",
    # Ethnicity (pcp12)
    "pcp12_maya", "pcp12_garifuna", "pcp12_xinka",
    "pcp12_afrodescendiente", "pcp12_ladino", "pcp12_extranjero", "pcp12_nulo",
    # Language (pcp15 — representative)
    "pcp15_espanol", "pcp15_kiche", "pcp15_qeqchi", "pcp15_mam", "pcp15_kaqchiquel",
    # Education
    "pcp17_a_ninguno", "pcp17_a_primaria", "pcp17_a_nivel_medio", "pcp17_a_licenciatura",
    # Literacy
    "pcp22_alfabeto", "pcp22_no_alfabeto",
    # Internet / technology
    "pch9_i_si", "pch9_i_no", "pch9_h_si", "pch9_m_si",
    # Water & sanitation
    "pch4_tuberia_dentro", "pch5_inodoro_red_drenajes", "pch5_no_tiene",
    # Cooking fuel
    "pch14_lena", "pch14_gas_propano",
    # Floor material
    "pcv5_tierra", "pcv5_torta_cemento",
    # Remittances / emigration
    "pch15_si", "pei1_si"
  ),
  etiqueta = c(
    "C\u00f3digo de departamento", "C\u00f3digo de municipio",
    "C\u00f3digo de lugar poblado (6 d\u00edgitos)", "Nombre del lugar poblado",
    "\u00c1rea (del registro de vivienda)", "Longitud del centroide", "Latitud del centroide",
    "Poblaci\u00f3n total", "Poblaci\u00f3n econ\u00f3micamente activa (conteo)",
    "Poblaci\u00f3n econ\u00f3micamente inactiva (conteo)",
    "Promedio de a\u00f1os de estudio", "Edad promedio al primer nacido vivo (mujeres)",
    "Promedio de cuartos por hogar", "Promedio de dormitorios por hogar",
    "Conteo: se identifica como Maya", "Conteo: se identifica como Gar\u00edfuna",
    "Conteo: se identifica como Xinka", "Conteo: se identifica como Afrodescendiente",
    "Conteo: se identifica como Ladino(a)", "Conteo: se identifica como Extranjero(a)",
    "Conteo: no respondi\u00f3 PCP12",
    "Conteo: idioma materno Espa\u00f1ol", "Conteo: idioma materno K'iche'",
    "Conteo: idioma materno Q'eqchi'", "Conteo: idioma materno Mam",
    "Conteo: idioma materno Kaqchiquel",
    "Conteo: ning\u00fan nivel educativo", "Conteo: primaria",
    "Conteo: nivel medio", "Conteo: licenciatura",
    "Conteo: sabe leer y escribir", "Conteo: no sabe leer y escribir",
    "Conteo: tiene internet", "Conteo: no tiene internet",
    "Conteo: tiene computadora", "Conteo: tiene carro",
    "Conteo: tuber\u00eda de agua dentro de la vivienda",
    "Conteo: inodoro conectado a red de drenajes",
    "Conteo: no tiene servicio sanitario",
    "Conteo: cocina con le\u00f1a", "Conteo: cocina con gas propano",
    "Conteo: piso de tierra", "Conteo: piso de torta de cemento",
    "Conteo: recibe remesas", "Conteo: hogar con emigrante desde 2002"
  ),
  tipo = c(
    rep("geogr\u00e1fica", 7),
    rep("escalar", 7),
    rep("\u00e9tnica", 7),
    rep("idioma", 5),
    rep("educaci\u00f3n", 4),
    rep("educaci\u00f3n", 2),
    rep("equipamiento", 4),
    rep("servicios", 3),
    rep("servicios", 2),
    rep("vivienda", 2),
    rep("econ\u00f3mica", 2)
  ),
  fuente = c(
    rep("geogr\u00e1fica", 7),
    rep("persona", 5),
    rep("hogar", 2),
    rep("persona", 7),
    rep("persona", 5),
    rep("persona", 4),
    rep("persona", 2),
    rep("hogar", 4),
    rep("hogar", 3),
    rep("hogar", 2),
    rep("vivienda", 2),
    rep("hogar", 2)
  ),
  stringsAsFactors = FALSE
)

.vals_lugares_poblados <- list(
  area = c(`1` = "Urbano", `2` = "Rural")
)


# ---- Describe functions ----

#' @keywords internal
.describe_impl <- function(vars_df, vals_list, variable = NULL, dataset_name = "") {
  if (is.null(variable)) {
    return(vars_df)
  }
  var_upper <- toupper(variable)
  var_lower <- tolower(variable)
  # Try case-insensitive match
  idx_upper <- which(toupper(vars_df$variable) == var_upper)
  idx_lower <- which(tolower(vars_df$variable) == var_lower)
  idx <- if (length(idx_upper) > 0) idx_upper else idx_lower
  if (length(idx) == 0) {
    stop(sprintf(
      "Variable '%s' no encontrada en %s.\nVariables disponibles: %s",
      variable, dataset_name, paste(vars_df$variable, collapse = ", ")
    ))
  }
  result <- as.list(vars_df[idx[1], ])
  key_upper <- vars_df$variable[idx[1]]
  key_lower <- tolower(key_upper)
  if (key_upper %in% names(vals_list)) {
    result$valores <- vals_list[[key_upper]]
  } else if (key_lower %in% names(vals_list)) {
    result$valores <- vals_list[[key_lower]]
  }
  result
}

#' Describe emigration variables
#'
#' @param variable Optional variable name (e.g. `"PEI3"`). If `NULL`,
#'   returns a summary table of all variables.
#' @return A data.frame (all variables) or a named list (single variable).
#' @examples
#' describe_emigracion()
#' describe_emigracion("PEI3")
#' @export
describe_emigracion <- function(variable = NULL) {
  .describe_impl(.vars_emigracion, .vals_emigracion, variable, "emigraci\u00f3n")
}

#' Describe household variables
#'
#' @param variable Optional variable name (e.g. `"PCH4"`). If `NULL`,
#'   returns a summary table of all variables.
#' @return A data.frame (all variables) or a named list (single variable).
#' @examples
#' describe_hogares()
#' describe_hogares("PCH4")
#' @export
describe_hogares <- function(variable = NULL) {
  .describe_impl(.vars_hogares, .vals_hogares, variable, "hogares")
}

#' Describe housing unit variables
#'
#' @param variable Optional variable name (e.g. `"PCV2"`). If `NULL`,
#'   returns a summary table of all variables.
#' @return A data.frame (all variables) or a named list (single variable).
#' @examples
#' describe_viviendas()
#' describe_viviendas("PCV2")
#' @export
describe_viviendas <- function(variable = NULL) {
  .describe_impl(.vars_vivienda, .vals_vivienda, variable, "viviendas")
}

#' @rdname describe_viviendas
#' @export
describe_vivienda <- describe_viviendas

#' Describe person-level variables
#'
#' @param variable Optional variable name (e.g. `"PCP12"`). If `NULL`,
#'   returns a summary table of all variables.
#' @return A data.frame (all variables) or a named list (single variable).
#' @examples
#' describe_personas()
#' describe_personas("PCP12")
#' @export
describe_personas <- function(variable = NULL) {
  .describe_impl(.vars_personas, .vals_personas, variable, "personas")
}

#' Describe lugares poblados columns
#'
#' Documents the key columns in the `lugares_poblados()` dataset. Since
#' the full dataset has 200+ columns, this function covers the most
#' analytically important ones. For the complete column list, use
#' `names(lugares_poblados())`.
#'
#' Each column name encodes its variable and category:
#' `pcp12_maya` = count of people who self-identify as Maya (from PCP12).
#' Columns ending in `_nulo` contain non-response counts.
#'
#' @param variable Optional column name (e.g. `"pcp12_maya"`). Case-insensitive.
#'   If `NULL`, returns a summary table of documented columns.
#' @return A data.frame (all documented columns) or a named list (single column).
#' @examples
#' describe_lugares_poblados()
#' describe_lugares_poblados("pcp12_maya")
#' describe_lugares_poblados("pch9_i_si")
#' describe_lugares_poblados("poblacion_total")
#' @export
describe_lugares_poblados <- function(variable = NULL) {
  .describe_impl(.vars_lugares_poblados, .vals_lugares_poblados,
                 variable, "lugares_poblados")
}
