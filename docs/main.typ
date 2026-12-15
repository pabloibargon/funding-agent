#import "template.typ": template, marine, aqua

#let titulo = "Sistema multiagente inteligente para la extracción y consulta de convocatorias de financiación pública"
#set document(title: titulo, author: "Pablo Ibarlucea", keywords: ("financiación pública", "sistemas multiagente", "extracción de información", "RAG"))
#show: template.with(
  subject: "Máster Universitario en Ciencia de Datos",
  title: titulo,
  subtitle: "Trabajo de fin de máster",
  tutor: "Diego Calvo Barreno",
  pra: "Esther Ibáñez",
  area: "Natural Language Processing and Visual Analytics",
  subarea: "Data Mining, Graphs and Natural Language Processing",
  author: "Pablo Ibarlucea",
  date: datetime(year: 2026, month: 12, day: 14),
)
#set par(leading: 0.63em, spacing: 0.94em)
#set heading(numbering: "1.1")
#show heading: set par(justify: false)
#show bibliography: set par(justify: false, leading: 0.54em, spacing: 0.77em)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  block(width: 100%, below: 1.4em, sticky: true)[
    #rect(width: 38pt, height: 4pt, fill: aqua)
    #v(5pt)
    #text(size: 20pt, weight: "bold", it)
  ]
}
#show heading.where(level: 2): set text(size: 14pt)
#show heading.where(level: 2): set block(above: 1.45em, below: 0.85em)
#show raw: set text(size: 9pt)
#set table(
  inset: (x: 5pt, y: 6pt),
  align: left + horizon,
  stroke: (rest: none, bottom: 0.4pt + rgb("#cfdeea")),
  fill: (_, y) => if y == 0 {marine} else if calc.even(y) {rgb("#eff6fb")},
)
#show table: set text(size: 9.5pt, hyphenate: false)
#show table: set par(justify: false, leading: 0.42em)
#show table.cell.where(y: 0): set text(fill: white, weight: "bold")
#show figure.caption: set text(size: 9.5pt)
#show figure.caption: set par(justify: false, leading: 0.42em)
#set figure(gap: 0.8em)
#show figure: set block(above: 1.35em, below: 1.35em)
#show figure.where(kind: table): set figure(supplement: [Tabla])
#show figure.caption: it => [#strong[#it.supplement #context it.counter.display(it.numbering)] #text("-") #it.body]
#show outline.entry: set par(justify: false)
#[
  #set text(size: 10.5pt)
  #set par(leading: 0.49em, spacing: 0.69em)
  #outline(title: [Índice], depth: 2, indent: 1em)
]
#[
  #set text(size: 10pt)
  #set par(leading: 0.48em, spacing: 0.66em)
  #outline(title: [Índice de tablas], target: figure.where(kind: table))
  #outline(title: [Índice de figuras], target: figure.where(kind: image))
]
#include "chapters/01-introduccion.typ"
#include "chapters/02-estado-del-arte.typ"
#include "chapters/03-metodologia.typ"
#include "chapters/04-rastreo.typ"
#include "chapters/05-extraccion.typ"
#include "chapters/06-recomendacion.typ"
#include "chapters/06-interfaz.typ"
#include "chapters/07-evaluacion.typ"
#include "chapters/08-resultados.typ"
#include "chapters/09-discusion.typ"
#include "chapters/10-conclusiones.typ"
#include "chapters/glosario.typ"
#bibliography("references.bib", title: [Referencias bibliográficas], style: "ieee")
#include "chapters/11-anexo.typ"
