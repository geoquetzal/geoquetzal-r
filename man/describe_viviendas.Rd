\name{describe_viviendas}
\alias{describe_viviendas}
\alias{describe_vivienda}
\title{Describe housing unit variables}
\usage{
describe_viviendas(variable = NULL)

describe_vivienda(variable = NULL)
}
\arguments{
\item{variable}{Optional variable name (e.g. \code{"PCV2"}). If \code{NULL},
returns a summary table of all variables.}
}
\value{
A data.frame (all variables) or a named list (single variable).
}
\description{
Returns variable metadata for the \code{viviendas()} dataset.
\code{describe_vivienda()} is a backward-compatible alias.
}
\examples{
describe_viviendas()
describe_viviendas("PCV2")
}
