// Cada barra parte de cero y ocupa la fracción indicada de una escala de 0 a 100.
#let comparacion(filas, leyenda, pie) = {
  let colores = (rgb("#000078"), rgb("#00859a"))
  let barra(valor, i) = grid(
    columns: (1fr, 33pt), gutter: 4pt, align: horizon,
    block(width: 100%, height: 9pt, fill: rgb("#eaf1f6"))[
      #block(width: valor * 1%, height: 9pt, fill: colores.at(i))
    ],
    align(right, text(size: 9pt, str(valor).replace(".", ",") + if calc.fract(valor) == 0 {",0"} else {""})),
  )
  figure(kind: image, caption: pie, block(width: 100%, inset: (x: 6pt, y: 5pt))[
    #set text(size: 9.5pt)
    #grid(columns: (auto, auto), column-gutter: 22pt,
      ..leyenda.enumerate().map(((i, nombre)) => [#box(width: 10pt, height: 9pt, fill: colores.at(i)) #nombre]))
    #v(8pt)
    #grid(columns: (29%, 1fr), row-gutter: 8pt, align: (left + horizon, left),
      ..filas.map(f => (f.first(), stack(dir: ttb, spacing: 3pt, barra(f.at(1), 0), barra(f.at(2), 1)))).flatten())
  ])
}
