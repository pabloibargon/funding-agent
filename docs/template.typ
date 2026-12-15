#let aqua = rgb("#73EDFF")
#let marine = rgb("#000078")

#let template(
  subject: [Nombre Asignatura],
  title: [PEC1: Nombre de Trabajo],
  subtitle: "",
  tutor: "", pra: "", area: "", subarea: "",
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

  import "chapters/ficha.typ": ficha
  set page(paper: "a4", margin: (left: 28pt, right: 23pt, top: 16pt, bottom: 30pt))
  rect(width: 100%, height: 235pt, fill: aqua, inset: 20pt)[
    #set par(leading: 0.39em)
    #text(size: 36pt, weight: "bold", hyphenate: false, title)
    #if subtitle != "" { v(-10pt); text(size: 24pt, subtitle) }
  ]
  v(5pt)
  grid(columns: (182pt, 1fr), gutter: 18pt,
    pad(top: 6pt, image("assets/portada-uoc.png", width: 100%)),
    rect(width: 100%, height: 490pt, fill: rgb("#eee"), inset: 18pt)[
      #set text(size: 23pt, hyphenate: false)
      #set par(leading: 0.43em, spacing: 0.75em)
      *#author*

      #subject

      #area#linebreak() #text(size: 20pt, subarea)

      *Tutor/a de TF*#linebreak() #tutor

      *Profesor/a responsable de la asignatura*#linebreak() #pra

      #date.display("[day]/[month]/[year]")
    ])
  pagebreak()
  set page(
    margin: (top: 100pt, bottom: 89pt, left: 100pt, right: 67pt),
    header-ascent: 29pt, footer-descent: 16pt,
    header: pad(left: -62pt, right: -14pt)[
      #grid(columns: (61pt, 127pt, 1fr), gutter: 5pt, align: top,
        rect(width: 100%, height: 46pt, fill: aqua, image("template/assets/logo.svg", width: 100%)),
        rect(width: 100%, height: 46pt, stroke: (top: 2pt + aqua, bottom: 2pt + aqua), inset: (y: 5pt))[
          #text(font: "Georgia", size: 10pt)[Universitat Oberta#linebreak() de Catalunya]
        ],
        rect(width: 100%, height: 46pt, stroke: (top: 2pt + aqua, bottom: 2pt + aqua), inset: (y: 5pt))[
          #text(size: 9pt, weight: "bold")[uoc.edu]
        ])
    ],
    footer: pad(left: -38pt, right: -20pt)[
      #set text(size: 8pt)
      #line(length: 100%, stroke: aqua + 1.5pt)
      #grid(columns: (1fr, 1fr), align: center, subject, date.display("[day]/[month]/[year]"))
    ],
  )
  v(1fr)
  pad(left: -22pt, bottom: 76pt, right: 110pt)[
    #set text(size: 11pt)
    #image("assets/cc-by.png", width: 66pt)#linebreak() © #date.year() #author#linebreak() Esta obra se distribuye bajo una licencia
    #link("https://creativecommons.org/licenses/by/4.0/deed.es")[#underline[Creative Commons Reconocimiento 4.0 Internacional (CC BY 4.0)]],
    salvo los materiales de terceros sujetos a sus respectivas condiciones de uso.
  ]
  pagebreak()
  ficha(title, author, tutor, pra, date, subject, area, subarea)
  pagebreak()

  set page(
    paper: "a4",
    number-align: center,
    header-ascent: 30%, footer-descent: 30%,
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
                  Universitat Oberta#linebreak() de Catalunya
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
