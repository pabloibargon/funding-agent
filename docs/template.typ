#let aqua = rgb("#73EDFF")
#let marine = rgb("#000078")

#let template(
  subject: [Nombre Asignatura],
  title: [PEC1: Nombre de Trabajo],
  subtitle: [Un subtítulo de la tarea],
  date: datetime.today(),
  author: "Nombre Del Autor",
  body,
  region: "es",
  lang: "es",
) = {
  let format_month(month) = {
    (
      (month == 1, "Enero"),
      (month == 2, "Febrero"),
      (month == 3, "Marzo"),
      (month == 4, "Abril"),
      (month == 5, "Mayo"),
      (month == 6, "Junio"),
      (month == 7, "Julio"),
      (month == 8, "Agosto"),
      (month == 9, "Septiembre"),
      (month == 10, "Octubre"),
      (month == 11, "Noviembre"),
      (month == 12, "Diciembre"),
      (true, "Unknown month"),
    )
      .find(t => t.at(0))
      .at(1)
  }
  let format-date(date) = {
    date.display(
      "[day padding:none]" + " de " + format_month(date.month()) + " de [year]",
    )
  }


  set text(region: "es", lang: "es", font: "Arial", fill: marine, size: 11pt)
  set heading(numbering: "1.1.1")

  set page(paper: "a4", margin: (x: 2cm, y: 2cm))
  grid(
    columns: (88pt, 1fr), gutter: 15pt, align: horizon,
    rect(fill: aqua, width: 88pt, height: 67pt, inset: 9pt)[
      #image("template/assets/logo.svg", width: 100%)
    ],
    stack(spacing: 5pt,
      text(size: 17pt, weight: "bold")[Universitat Oberta de Catalunya],
      text(size: 14pt, subject),
    ),
  )
  v(2cm)
  rect(width: 100%, fill: aqua, inset: (x: 20pt, y: 27pt))[
    #set par(leading: 0.62em, justify: false)
    #text(size: 15pt, weight: "bold", subtitle)
    #v(17pt)
    #text(size: 32pt, weight: "bold", hyphenate: false, title)
  ]
  v(1fr)
  line(length: 100%, stroke: 2pt + aqua)
  v(12pt)
  text(size: 23pt, weight: "bold", author)
  v(9pt)
  text(size: 14pt, lower(format-date(date)))
  pagebreak()

  set page(
    paper: "a4",
    number-align: center,
    margin: (top: 4cm, bottom: 4cm, left: 3.4cm, right: 2cm),
    header: [
      #pad(left: -2.4cm, [
        #grid(
          columns: (70pt, 30%, 1fr),
          gutter: 5pt,
          rect(
            width: 100%,
            inset: (left: 3pt, right: 0pt, y: 0pt),
            fill: aqua,
            [
              #image("template/assets/logo.svg")
            ],
          ),
          rect(
            stroke: (top: 2pt + aqua, bottom: 2pt + aqua),
            width: 100%,
            height: 45.5pt,
          )[
            #align(horizon, [
              #par(leading: 4pt, spacing: 0pt, [
                #text(font: "Georgia", size: 9pt, fill: marine, [
                  Universitat Oberta de Catalunya
                ])
              ])
            ])
          ],
          rect(
            stroke: (top: 2pt + aqua, bottom: 2pt + aqua),
            width: 100%,
            height: 45.5pt,
          )[
            #align(horizon, [
              #text(font: "Arial", fill: marine, [
                #link("https://www.uoc.edu", "uoc.edu")
              ])
            ])
          ],
        )
      ])
    ],
    footer: context [
      #grid(
        columns: (40%, 1fr, 1fr),
        gutter: 5pt,
        rect(width: 100%, stroke: (top: 2pt + aqua), [
          #author
        ]),
        rect(width: 100%, stroke: (top: 2pt + aqua), [
          #lower(format-date(date))
        ]),
        rect(width: 100%, stroke: (top: 2pt + aqua), [
          #text(font: "Arial", weight: "bold", fill: marine, [
            pág. #counter(page).display()
          ])
        ]),
      )
    ],
  )

  set par(justify: true)
  set cite(style: "ieee")
  set image(width: 75%)
  set text(region: region, lang: lang)

  show link: underline

  body
}
