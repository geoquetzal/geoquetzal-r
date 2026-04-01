\name{describe_lugares_poblados}
\alias{describe_lugares_poblados}
\title{Describe lugares poblados columns}
\usage{
describe_lugares_poblados(variable = NULL)
}
\arguments{
\item{variable}{Optional column name (e.g. \code{"pcp12_maya"}). Case-insensitive.
If \code{NULL}, returns a summary table of documented columns.}
}
\value{
A data.frame (all documented columns) or a named list (single column),
including \code{variable}, \code{etiqueta}, \code{tipo}, and \code{fuente}.
}
\description{
Documents the key columns in the \code{lugares_poblados()} dataset.
Since the full dataset has 200+ columns, this function covers the most
analytically important ones. For the complete column list, use
\code{names(lugares_poblados())}.

Column names encode variable and category: \code{pcp12_maya} = count of
people self-identifying as Maya (from PCP12). Columns ending in \code{_nulo}
contain non-response counts. The \code{fuente} field indicates the source
census table (persona, hogar, or vivienda).
}
\examples{
describe_lugares_poblados()
describe_lugares_poblados("pcp12_maya")
describe_lugares_poblados("pch9_i_si")
describe_lugares_poblados("poblacion_total")
}
\seealso{
\code{\link{lugares_poblados}()} for the data itself.
}
