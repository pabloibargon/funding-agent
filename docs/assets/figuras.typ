// Diagramas vectoriales generados con diagramas.py.
#let diagrama(nombre, pie) = figure(
  image(nombre + ".svg", width: 100%),
  kind: image, caption: pie,
)

// Capturas de la sesión de ejemplo en Funding Agent.
#let captura(nombre, pie, ancho: 100%) = figure(
  align(center, image("capturas/funding-" + nombre + ".png", width: ancho)),
  kind: image, caption: pie,
)

// Recuadro para ejemplos de configuración, entradas y salidas ilustrativas.
#let ejemplo(titulo, cuerpo) = block(
  width: 100%,
  breakable: false,
  fill: rgb("#eef5f8"),
  stroke: (left: 3pt + rgb("#168a9d")),
  inset: (x: 12pt, y: 9pt),
  radius: 3pt,
  above: 0.9em,
  below: 0.9em,
)[
  #text(size: 9pt, weight: "bold", fill: rgb("#15516a"))[#titulo]
  #v(5pt)
  #set par(justify: false)
  #set text(size: 8.5pt, fill: rgb("#32677e"))
  #set raw(theme: none)
  #show raw: set text(size: 6.3pt, fill: rgb("#263746"), font: "DejaVu Sans Mono")
  #cuerpo
]
