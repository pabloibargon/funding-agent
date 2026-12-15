#import "00-resumen.typ": resumen, abstract

#let ficha(title, author, tutor, pra, date, subject, area, subarea) = {
  set par(leading: 0.37em, spacing: 0.55em)
  set text(size: 10pt, hyphenate: false)
  let field = table.cell.with(align: right + horizon, fill: white)
  let band = table.cell.with(colspan: 2, fill: white)
  pad(left: -6pt, text(size: 25pt, weight: "bold")[Ficha del Trabajo Final])
  v(1pt)
  table(
    columns: (31%, 1fr),
    stroke: 0.8pt + black, fill: rgb("#e7e6e6"), inset: 4pt,
    field[*Título del trabajo:*], title,
    field[*Nombre del autor/a:*], author,
    field[*Nombre del Tutor/a de TF:*], tutor,
    field[*Nombre del/de la PRA:*], pra,
    field[*Fecha de entrega:*], date.display("[month]/[year]"),
    field[*Titulación o programa:*], subject,
    field[*Área del Trabajo Final:*], area,
    field[*Subárea:*], subarea,
    field[*Idioma del trabajo:*], [Castellano],
    field[*Palabras clave:*], [Financiación pública, sistemas multiagente, recuperación de información],
    band[*Resumen del Trabajo*],
    table.cell(colspan: 2, resumen),
    band[*Abstract*],
    table.cell(colspan: 2, abstract),
  )
}
