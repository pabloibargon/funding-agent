// Cada área admite una imagen vectorial o ráster sin alterar su altura.
// Por ejemplo, sustituir none por "arquitectura.svg" en la clave correspondiente.
#let archivos = (
  arquitectura: none,
  navegacion: none,
  extraccion: none,
  consulta: none,
)
#let diagrama(nombre, pie, alto: 68mm) = {
  let archivo = archivos.at(nombre)
  figure(
    block(width: 100%, height: alto,
      stroke: if archivo == none {0.6pt + rgb("#bbcede")},
    )[
      #if archivo != none {
        image(archivo, width: 100%, height: 100%, fit: "contain")
      }
    ],
    kind: image, caption: pie,
  )
}
