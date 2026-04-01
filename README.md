# 🦜 GeoQuetzal

🌐 **English** | [Leer en español](README.es.md) | [Python version](https://pypi.org/project/geoquetzal/) | [geoquetzal.org](https://geoquetzal.org)

**Geographic and census data for Guatemala — the first library of its kind for Central America.**

GeoQuetzal gives Guatemalan researchers programmatic access to administrative boundaries, census microdata, and sub-municipal locality indicators, following the same philosophy as [`tigris`](https://github.com/walkerke/tigris)/[`tidycensus`](https://walker-data.com/tidycensus/) for the US and [`geobr`](https://github.com/ipeaGIT/geobr) for Brazil.

```r
library(geoquetzal)

deptos <- departamentos()
plot(deptos["departamento"])
```

## Installation

```r
# From GitHub (CRAN submission pending)
remotes::install_github("geoquetzal/geoquetzal-r")
```

**Requirements:** R >= 4.1, `sf`, `jsonlite`, `stringi`, `curl`.
The `nanoparquet` package is needed for census microdata:

```r
install.packages("nanoparquet")
```

## Datasets

| Dataset | Records | Storage | Source |
|---|---|---|---|
| Boundaries | 22 deptos / 340 municipios | Bundled (~1 MB) | MINFIN |
| Lagos | 2 lakes | Bundled | MINFIN |
| Emigración | 242,203 | GitHub (~1.6 MB) | INE Censo 2018 |
| Hogares | 3,275,931 | GitHub (~38 MB) | INE Censo 2018 |
| Viviendas | ~3,300,000 | GitHub (~30 MB) | INE Censo 2018 |
| Personas | 14,901,286 | GitHub (~333 MB) | INE Censo 2018 |
| Lugares Poblados | 20,254 | GitHub | INE Censo 2018 |

## Quick Start

### Administrative Boundaries

```r
library(geoquetzal)

# All 22 departamentos (loads instantly, no internet)
deptos <- departamentos()

# By name or code (accent-insensitive)
departamentos("Sacatepequez")
departamentos(3)
departamentos(region = "V - Central")

# Municipios — all 340 with INE codes
municipios("Sacatepequez")
municipios(name = "Antigua Guatemala")
municipios(name = 301)

# Lakes overlay
library(ggplot2)
ggplot() +
  geom_sf(data = departamentos(), fill = "lightyellow", color = "gray") +
  geom_sf(data = lagos(), fill = "lightblue", color = "steelblue") +
  theme_minimal()
```

### Census Microdata

```r
library(geoquetzal)

# Emigration records
df <- emigracion(departamento = "Huehuetenango")

# Households
df <- hogares(departamento = "Sacatepequez")

# Housing units  (vivienda() is a backward-compatible alias)
df <- viviendas(departamento = 3)

# Person-level
df <- personas(departamento = "Guatemala")
```

### Sub-Municipal Data (Lugares Poblados)

```r
library(geoquetzal)

# Pre-aggregated indicators for all 20,254 lugares poblados
df <- lugares_poblados()

# Filter by departamento or municipio
df <- lugares_poblados(departamento = "Sacatepequez")
df <- lugares_poblados(municipio = "Antigua Guatemala")

# Compute internet access rate per lugar poblado
df$pct_internet <- df$pch9_i_si / (df$pch9_i_si + df$pch9_i_no) * 100

# Look up what a column means
describe_lugares_poblados("pch9_i_si")
# $variable: "pch9_i_si"
# $etiqueta: "Conteo: tiene internet"
# $fuente:   "hogar"
```

### Explore Variables

```r
describe_hogares()              # all 37 household variables
describe_hogares("PCH4")        # water source — values and labels
describe_personas("PCP12")      # ethnic self-identification
describe_viviendas("PCV2")      # wall material
describe_lugares_poblados()     # key lugar poblado columns
```

## Choropleth Maps

### Municipality level (ggplot2)

```r
library(geoquetzal)
library(ggplot2)
library(dplyr)

df <- hogares(departamento = "Sacatepequez")
pct <- df |>
  group_by(MUNICIPIO) |>
  summarise(pct_internet = mean(PCH9_I == 1, na.rm = TRUE) * 100)

munis   <- municipios("Sacatepequez")
result  <- merge(munis, pct, by.x = "codigo_muni", by.y = "MUNICIPIO")

ggplot(result) +
  geom_sf(aes(fill = pct_internet), color = "white") +
  scale_fill_viridis_c(name = "% Internet") +
  theme_minimal() +
  labs(title = "Internet access in Sacatepéquez")
```

### Sub-municipal level with Voronoi polygons

Since INE does not publish official lugar poblado boundaries, GeoQuetzal
generates Voronoi approximations for choropleth mapping at the sub-municipal level.

```r
library(geoquetzal)
library(ggplot2)

# Voronoi polygons clipped to municipio boundary
vor <- voronoi_lugares_poblados(municipio = "Antigua Guatemala")

# Census indicators per lugar poblado
lp  <- lugares_poblados(municipio = "Antigua Guatemala")
lp  <- lp[, !names(lp) %in% c("nombre", "lat", "longitud", "area")]

# Join and map
gdf <- merge(vor, lp, by = c("departamento", "municipio", "lugar_poblado"))
gdf$pct_internet <- gdf$pch9_i_si / (gdf$pch9_i_si + gdf$pch9_i_no) * 100

ggplot(gdf) +
  geom_sf(aes(fill = pct_internet), color = "white", linewidth = 0.3) +
  scale_fill_viridis_c(name = "% Internet") +
  theme_minimal() +
  labs(title = "Internet access per lugar poblado",
       subtitle = "Antigua Guatemala — Censo 2018")
```

### Interactive map with mapview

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

### Animated choropleth with Plotly

```r
library(geoquetzal)
library(dplyr)
library(plotly)
library(sf)
library(jsonlite)

df    <- emigracion() |> filter(PEI5 != 9999, PEI5 <= 2018)
deptos <- departamentos()

agg <- df |>
  count(DEPARTAMENTO, PEI5, name = "emigrantes") |>
  right_join(
    expand.grid(DEPARTAMENTO = sort(unique(deptos$codigo_depto)),
                PEI5 = seq(min(df$PEI5), 2018)),
    by = c("DEPARTAMENTO", "PEI5")
  ) |>
  mutate(emigrantes = replace_na(emigrantes, 0)) |>
  arrange(DEPARTAMENTO, PEI5) |>
  group_by(DEPARTAMENTO) |>
  mutate(emigrantes_acum = cumsum(emigrantes)) |>
  ungroup() |>
  left_join(st_drop_geometry(deptos[, c("codigo_depto", "departamento")]),
            by = c("DEPARTAMENTO" = "codigo_depto"))

tmp     <- tempfile(fileext = ".geojson")
st_write(deptos, tmp, quiet = TRUE)
geojson <- fromJSON(readLines(tmp), simplifyVector = FALSE)
for (i in seq_along(geojson$features)) {
  geojson$features[[i]]$id <- geojson$features[[i]]$properties$codigo_depto
}

plot_ly(data = agg, type = "choropleth", geojson = geojson,
        locations = ~DEPARTAMENTO, z = ~emigrantes_acum, frame = ~PEI5,
        colorscale = "YlOrRd", reversescale = TRUE,
        zmin = 0, zmax = max(agg$emigrantes_acum),
        colorbar = list(title = "Emigrants<br>accumulated")) |>
  layout(title = "Cumulative emigration by department — Censo 2018",
         geo = list(fitbounds = "locations", visible = FALSE)) |>
  animation_slider(currentvalue = list(prefix = "Up to: "))
```

## Data Sources & Attribution

- **Boundaries**: [MINFIN Guatemala](https://github.com/minfin-bi/Mapas-TopoJSON-Guatemala) — 340 municipios
- **Country outline**: [GADM v4.1](https://gadm.org) — academic/non-commercial use only
- **Census microdata**: [INE Guatemala](https://censo2018.ine.gob.gt/descarga) — XII Censo 2018 (public data)
- **Hosted Parquet files**: [github.com/geoquetzal/censo2018](https://github.com/geoquetzal/censo2018/releases)

See [geoquetzal.org/fuentes](https://geoquetzal.org/fuentes.html) for full attribution details.

## Also available in Python

```bash
pip install geoquetzal
```

Same data, same API philosophy, in Python. See the [Python package](https://pypi.org/project/geoquetzal/).

## Authors

Developed by **Jorge Yass** and **Anasilvia Salazar** — lecturers at
Universidad del Valle de Guatemala (UVG) and PhD candidates at Iowa State
University (ISU).

Inspired while mentoring Data Science for Public Good teams and realizing
that Guatemala — and Central America — had no equivalent to `tidycensus`
or `geobr`.

[![ORCID](https://img.shields.io/badge/ORCID-0000--0002--1734--1819-green)](https://orcid.org/0000-0002-1734-1819)
Jorge Yass ·
[![ORCID](https://img.shields.io/badge/ORCID-0000--0002--1849--7751-green)](https://orcid.org/0000-0002-1849-7751)
Anasilvia Salazar

## License

MIT. Census data is public information from INE Guatemala.
GADM boundary data is subject to [GADM's license](https://gadm.org/license.html)
(free for academic/non-commercial use).
