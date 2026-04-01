# 🦜 GeoQuetzal

🌐 [Read in English](README.md) | **Español** | [Versión Python](https://pypi.org/project/geoquetzal/) | [geoquetzal.org](https://geoquetzal.org)

**Datos geográficos y censales de Guatemala — la primera librería de su tipo para Centroamérica.**

GeoQuetzal le da a investigadores guatemaltecos acceso programático a límites administrativos, microdatos censales e indicadores sub-municipales, siguiendo la filosofía de [`tidycensus`](https://walker-data.com/tidycensus/) para Estados Unidos y [`geobr`](https://ipeagit.github.io/geobr/) para Brasil.

```r
library(geoquetzal)

deptos <- departamentos()
plot(deptos["departamento"])
```

## Instalación

```r
# Desde GitHub (envío a CRAN pendiente)
remotes::install_github("geoquetzal/geoquetzal-r")
```

**Requisitos:** R >= 4.1, `sf`, `jsonlite`, `stringi`, `curl`.
El paquete `nanoparquet` es necesario para los microdatos censales:

```r
install.packages("nanoparquet")
```

## Datasets

| Dataset | Registros | Almacenamiento | Fuente |
|---|---|---|---|
| Límites | 22 deptos / 340 municipios | Incluido (~1 MB) | MINFIN |
| Lagos | 2 lagos | Incluido | MINFIN |
| Emigración | 242,203 | GitHub (~1.6 MB) | INE Censo 2018 |
| Hogares | 3,275,931 | GitHub (~38 MB) | INE Censo 2018 |
| Viviendas | ~3,300,000 | GitHub (~30 MB) | INE Censo 2018 |
| Personas | 14,901,286 | GitHub (~333 MB) | INE Censo 2018 |
| Lugares Poblados | 20,254 | GitHub | INE Censo 2018 |

## Inicio Rápido

### Límites Administrativos

```r
library(geoquetzal)

# Los 22 departamentos (carga instantánea, sin internet)
deptos <- departamentos()

# Por nombre o código (sin importar acentos)
departamentos("Sacatepequez")
departamentos(3)
departamentos(region = "V - Central")

# Municipios — los 340 con códigos INE
municipios("Sacatepequez")
municipios(name = "Antigua Guatemala")
municipios(name = 301)

# Lagos para mapas más bonitos
library(ggplot2)
ggplot() +
  geom_sf(data = departamentos(), fill = "lightyellow", color = "gray") +
  geom_sf(data = lagos(), fill = "lightblue", color = "steelblue") +
  theme_minimal()
```

### Microdatos Censales

```r
library(geoquetzal)

# Emigración
df <- emigracion(departamento = "Huehuetenango")

# Hogares
df <- hogares(departamento = "Sacatepequez")

# Viviendas  (vivienda() es un alias compatible con versiones anteriores)
df <- viviendas(departamento = 3)

# Personas
df <- personas(departamento = "Guatemala")
```

### Datos Sub-Municipales (Lugares Poblados)

```r
library(geoquetzal)

# Indicadores pre-agregados para los 20,254 lugares poblados
df <- lugares_poblados()

# Filtrar por departamento o municipio
df <- lugares_poblados(departamento = "Sacatepequez")
df <- lugares_poblados(municipio = "Antigua Guatemala")

# Calcular % de hogares con internet por lugar poblado
df$pct_internet <- df$pch9_i_si / (df$pch9_i_si + df$pch9_i_no) * 100

# Consultar qué significa una columna
describe_lugares_poblados("pch9_i_si")
# $variable: "pch9_i_si"
# $etiqueta: "Conteo: tiene internet"
# $fuente:   "hogar"
```

### Explorar Variables

```r
describe_hogares()              # las 37 variables del dataset de hogares
describe_hogares("PCH4")        # fuente de agua — valores y etiquetas
describe_personas("PCP12")      # autoidentificación étnica
describe_viviendas("PCV2")      # material de paredes
describe_lugares_poblados()     # columnas clave de lugares poblados
```

## Mapas Coropléticos

### Nivel municipio (ggplot2)

```r
library(geoquetzal)
library(ggplot2)
library(dplyr)

df <- hogares(departamento = "Sacatepequez")
pct <- df |>
  group_by(MUNICIPIO) |>
  summarise(pct_internet = mean(PCH9_I == 1, na.rm = TRUE) * 100)

munis  <- municipios("Sacatepequez")
result <- merge(munis, pct, by.x = "codigo_muni", by.y = "MUNICIPIO")

ggplot(result) +
  geom_sf(aes(fill = pct_internet), color = "white") +
  scale_fill_viridis_c(name = "% Internet") +
  theme_minimal() +
  labs(title = "Acceso a internet en Sacatepéquez")
```

### Nivel sub-municipal con polígonos Voronoi

El INE no publica límites oficiales de lugares poblados. GeoQuetzal genera
aproximaciones mediante teselación Voronoi para mapas coropléticos sub-municipales.

```r
library(geoquetzal)
library(ggplot2)

# Polígonos Voronoi recortados al límite municipal
vor <- voronoi_lugares_poblados(municipio = "Antigua Guatemala")

# Indicadores censales por lugar poblado
lp  <- lugares_poblados(municipio = "Antigua Guatemala")
lp  <- lp[, !names(lp) %in% c("nombre", "lat", "longitud", "area")]

# Join y mapa
gdf <- merge(vor, lp, by = c("departamento", "municipio", "lugar_poblado"))
gdf$pct_internet <- gdf$pch9_i_si / (gdf$pch9_i_si + gdf$pch9_i_no) * 100

ggplot(gdf) +
  geom_sf(aes(fill = pct_internet), color = "white", linewidth = 0.3) +
  scale_fill_viridis_c(name = "% Internet") +
  theme_minimal() +
  labs(title = "Acceso a internet por lugar poblado",
       subtitle = "Antigua Guatemala — Censo 2018")
```

### Mapa interactivo con mapview

```r
library(geoquetzal)
library(dplyr)
library(mapview)

df    <- hogares(departamento = "Sacatepequez")
pct   <- df |> group_by(MUNICIPIO) |>
  summarise(pct_internet = round(mean(PCH9_I == 1, na.rm = TRUE) * 100, 1))
munis  <- municipios("Sacatepequez")
result <- merge(munis, pct, by.x = "codigo_muni", by.y = "MUNICIPIO")

mapview(result, zcol = "pct_internet", layer.name = "% Internet",
        label = "municipio")
```

## Fuentes de Datos y Atribución

- **Límites administrativos**: [MINFIN Guatemala](https://github.com/minfin-bi/Mapas-TopoJSON-Guatemala) — 340 municipios
- **Contorno nacional**: [GADM v4.1](https://gadm.org) — solo uso académico/no comercial
- **Microdatos censales**: [INE Guatemala](https://censo2018.ine.gob.gt/descarga) — XII Censo 2018 (datos públicos)
- **Archivos Parquet**: [github.com/geoquetzal/censo2018](https://github.com/geoquetzal/censo2018/releases)

Consulte [geoquetzal.org/fuentes](https://geoquetzal.org/fuentes.html) para información completa de atribución.

## También disponible en Python

```bash
pip install geoquetzal
```

Los mismos datos, la misma filosofía de API, en Python. Ver el [paquete Python](https://pypi.org/project/geoquetzal/).

## Autores

Desarrollado por **Jorge Yass** y **Anasilvia Salazar** — docentes en la
Universidad del Valle de Guatemala (UVG) y candidatos a doctorado en Iowa
State University (ISU).

Inspirado al acompañar equipos de Data Science for Public Good y reconocer
que Guatemala — y Centroamérica — no tenía un equivalente a `tidycensus`
o `geobr`.

## Licencia

MIT. Los datos censales son información pública del INE Guatemala.
Los datos de límites de GADM están sujetos a la
[licencia de GADM](https://gadm.org/license.html)
(gratuito para uso académico/no comercial).
