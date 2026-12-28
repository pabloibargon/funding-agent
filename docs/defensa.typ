// Desde la raíz del proyecto: typst compile docs/defensa.typ
// Fuentes: memoria (capítulos 4–7, conclusiones y anexos B y C) y resultados del benchmark.
#import "template.typ": marine, aqua

#let ink = rgb("#162740")
#let muted = rgb("#485a6f")
#let wash = rgb("#f2f5f8")
#let rule = rgb("#d5dee7")
#let shade = rgb("#95a5b8")
#let canvas = rgb("#fcfdfe")
#let title = "Sistema multiagente inteligente para la extracción y consulta de convocatorias de financiación pública"
#let opportunity = "Increasing energy efficiency of AI systems strand one"
#set document(title: title, author: "Pablo Ibarlucea")
#set page(width: 800pt, height: 450pt, fill: canvas,
  margin: (x: 43pt, top: 29pt, bottom: 40pt),
  footer: context {
    let n = counter(page).get().first()
    if n > 1 {
      set text(size: 10pt, fill: muted)
      [Pablo Ibarlucea, defensa del TFM #h(1fr) UOC #h(17pt) #str(n)]
    }
  })
#set text(font: ("Inter", "Lato", "DejaVu Sans"), size: 16pt, lang: "es", fill: ink)
#set par(leading: 0.39em, spacing: 0.78em)
#let kicker(body) = text(size: 10.5pt, weight: "bold", tracking: 1.15pt, fill: muted, upper(body))
#let fine(body) = text(size: 12.5pt, fill: muted, body)
#let point(head, body) = [
  #text(size: 14pt, weight: "bold", head) \
  #body
]
#let box(body, inset: 14pt) = block(width: 100%, fill: wash, inset: inset, radius: 4pt, body)
#let cols(left, right, widths: (1fr, 1fr)) = grid(columns: widths, gutter: 23pt, align: top, left, right)
#let slide(heading, body) = {
  pagebreak(weak: true)
  block(below: 17pt)[
    #text(size: 14pt, weight: "bold", fill: marine, heading)
    #v(8pt)
    #line(length: 100%, stroke: 0.65pt + rule)
  ]
  v(0.42fr)
  body
  v(1fr)
}
#let diagram(name, alt, width: 100%) = {
  align(center, image("assets/" + name + ".svg", width: width, alt: alt))
}
#let shot(file, alt, width: 100%) = block(width: width, stroke: 0.65pt + rule,
  image("assets/capturas/" + file + ".png", width: 100%, alt: alt),
)
#let crop(file, alt, x: 0, y: 0, w: 1, ratio: 0.5, image-ratio: 1) = layout(size => {
  let full = size.width / w
  block(width: 100%, height: size.width * ratio, clip: true, stroke: 0.65pt + rule)[
    #place(top + left, dx: -full * x, dy: -full * y,
      image("assets/capturas/" + file + ".png", width: full, height: full * image-ratio, alt: alt))
  ]
})
#let metric(value, label) = [
  #text(size: 24pt, weight: "bold", fill: marine, value) \
  #text(size: 14pt, label)
]
#let data-table(widths, ..cells) = table(
  columns: widths, align: (left, ..widths.slice(1).map(_ => left)),
  inset: (x: 9pt, y: 10pt), stroke: (rest: none, bottom: 0.55pt + rule),
  fill: (_, y) => if y == 0 { wash },
  ..cells.pos(),
)

#block(fill: aqua, width: 35pt, height: 4pt)
#v(32pt)
#block(width: 680pt)[
  #set par(leading: 0.24em)
  #text(size: 39pt, weight: "bold", fill: marine, title)
]
#v(1fr)
#text(size: 23pt, weight: "bold")[Pablo Ibarlucea] \
Máster Universitario en Ciencia de Datos
#v(6pt)
#fine[Tutor Diego Calvo Barreno #h(1fr) Diciembre de 2026]

#slide[Caso de estudio de financiación para un proyecto de IA][
  #cols([
    El caso toma una convocatoria real de Innovate UK y simula la consulta de una pequeña empresa británica. La empresa desarrolla software para reducir el consumo eléctrico de los modelos de IA y solicita financiación para un estudio de viabilidad.

    #point[Necesidad de información][¿Puede presentarse por su cuenta? ¿Qué importe puede solicitar por proyecto en la primera fase?]

    El listado anuncia el presupuesto global. El intervalo aplicable a cada proyecto se encuentra en la ficha de la convocatoria.
  ], box(inset: 10pt)[
    #kicker[Innovate UK en el portal de UKRI]
    #v(8pt)
    #text(size: 20pt, weight: "bold", opportunity)
    #v(7pt)
    #metric[£32 millones][Presupuesto total anunciado por UK Research and Innovation (UKRI)]
  ], widths: (1.05fr, 1fr))
]

#slide[Objetivo y preguntas de investigación][
  El objetivo es determinar qué partes del rastreo, la recomendación y la consulta de ayudas se pueden automatizar con *modelos compactos ejecutados localmente en CPU*. Las decisiones y respuestas deben poder revisarse en las fuentes originales.

  #v(9pt)
  #set text(size: 15pt)
  #data-table((0.55fr, 2.45fr),
    [*Dimensión*], [*Pregunta de investigación*],
    [Rastreo], [¿Cómo reconocer listados de distintos portales, reutilizar un recorrido y detectar cambios en las páginas?],
    [Extracción], [¿Cómo influyen la división del texto y la selección de fragmentos en la recuperación de requisitos?],
    [Consulta], [¿Hasta qué punto la verificación de citas evita respuestas sin respaldo o interpretaciones erróneas?],
  )
]

#slide[Arquitectura del sistema][
  #diagram("arquitectura", "Arquitectura del sistema con Crawlstr, Funding Agent, el catálogo PostgreSQL y los servicios de inferencia", width: 69%)
  #v(7pt)
  #fine[Los servicios de inferencia se ejecutan localmente en CPU. Crawlstr prepara el catálogo de fichas, anexos y evidencias. Funding Agent reutiliza ese catálogo para recomendar ayudas y responder preguntas. PostgreSQL almacena los vectores y pgvector los compara.]
]

#slide[Modelos compactos y funciones en CPU][
  El prototipo asigna cada operación a un modelo especializado. Los modelos que intervienen en el rastreo y en la consulta documental van de *287 millones a 1.920 millones de parámetros*.

  #v(7pt)
  #set text(size: 14pt)
  #data-table((1.08fr, 0.76fr, 2.45fr),
    [*Modelo*], [*Parámetros*], [*Función*],
    [GLiNER2.5 multi], [287 millones], [Extrae campos y posiciones del texto en los resúmenes.],
    [EmbeddingGemma], [300 millones], [Representa textos como vectores para buscar fichas y pasajes.],
    [LFM3-1.7B], [1.730 millones], [Propone etiquetas de atributos y redacta respuestas con citas.],
    [d1-2B], [1.920 millones], [Elige acciones y comprueba la relevancia de pasajes, requisitos y citas.],
    [Qwen3.5-4B], [4.000 millones], [Genera y consolida las preguntas del cuestionario antes de la sesión.],
  )
]

#slide[Descubrimiento del listado en UKRI][
  #cols([
    #point[Acceso al portal][Crawlstr abre el buscador Funding Finder mediante Playwright, que automatiza el navegador. El agente rechaza las cookies y comprueba que el listado queda accesible.]

    #point[Identificación de registros][Crawlstr agrupa las tarjetas que repiten la misma estructura. El modelo de decisión d1-2B revisa una muestra y elige qué grupo contiene las convocatorias. El navegador recoge todas las fichas del grupo con una sola regla.]
  ], [
    #crop("ukri-listado", "Listado de UKRI con la tarjeta Full ADOPT Grant: Round 11",
      y: 0.465, ratio: 0.50, image-ratio: 900 / 920)
    #v(4pt)
    #fine[Tarjeta de ejemplo en el listado de UKRI. La captura muestra otra ayuda de Innovate UK, «Full ADOPT Grant».]
  ])
]

#slide[Compilación del flujo de navegación][
  #cols([
    #diagram("navegacion", "Secuencia de validación del listado, compilación del localizador y comprobación del avance")
  ], [
    #set text(size: 14.5pt)
    En CPU, d1-2B puntúa las opciones que le ofrece el navegador en una sola pasada. Crawlstr traduce el grupo elegido a un localizador: una regla que recupera las mismas fichas en el mismo orden.

    Antes de guardar el recorrido, Crawlstr prueba si el control de paginación permite avanzar repetidamente. Si no puede validar el avance, conserva las fichas de la primera página.
  ], widths: (2fr, 1fr))
]

#slide[Validación y reutilización del recorrido][
  #cols([
    #point[Primera visita][Se prueba «Next» y se comprueba que sigue siendo el mismo listado y aparecen fichas nuevas. Se guardan la URL inicial, las acciones para llegar al listado, el localizador y el control de avance.]

    #point[Actualizaciones][En una nueva visita, Playwright repite las acciones guardadas y recupera las fichas del listado actualizado sin volver a consultar al modelo para decidir cada acción.]
  ], [
    #shot("ukri-paginacion", "Controles de paginación de UKRI: 1, 2, 13 y Next")
    #v(8pt)
    #box[
      #point[Controles en cada ejecución][Las fichas deben ser visibles. Para seguir avanzando, «Next» debe ser único, estar habilitado y traer fichas que aún no se habían visto.]
    ]
  ], widths: (1.14fr, 1fr))
]

#slide[Procedimiento de extracción de evidencias][
  #diagram("evidencias", "Selección de fuentes, localización de texto literal, ampliación del contexto y filtrado", width: 87%)
  #v(12pt)
  #cols([
    #set text(size: 14pt)
    #point[Selección de pasajes][Crawlstr precalcula los vectores de la ficha con EmbeddingGemma. Para localizar un requisito, consulta los fragmentos más relevantes y los anexos enlazados desde ellos.]

    #point[Registro de la evidencia][El extractor amplía el texto detectado a su oración o párrafo. Guarda el pasaje, el enlace a la fuente y su ubicación.]
  ], box(inset: 10pt)[
    #set text(size: 14pt)
    #point[Ejemplo de la ayuda de Innovate UK][En el pasaje anotado de UKRI, el extractor conservó juntas dos oraciones. La primera admite a las «#text(lang: "en")[UK registered small and medium-sized enterprises]». La segunda exige un plan de comercialización a los organismos de investigación.]
  ], widths: (1.04fr, 1fr))
]

#slide[Descubrimiento automático de atributos][
  Crawlstr aprende qué campos aparecen en los resúmenes de cada portal. Para UKRI, el esquema obtenido distingue la publicación, la apertura y el cierre de una convocatoria.

  #v(12pt)
  #cols([
    #point[Propuesta de campos][El generador lee hasta diez resúmenes y propone etiquetas acompañadas de valores literales.]

    #point[Validación del esquema][GLiNER2.5 prueba las etiquetas en la muestra completa. Se favorecen los campos frecuentes, con valores que varían entre fichas y sin duplicar otro campo.]
  ], [
    #set text(size: 13.5pt)
    #text(weight: "bold")[Ejemplo extraído de «Full ADOPT Grant: Round 11»]
    #v(5pt)
    #data-table((0.85fr, 1.65fr, 0.79fr),
      [*Campo*], [*Valor en el resumen*], [*Posición*],
      [Cierre], [3 February 2027 11:00am UK time], [\[503, 534)],
      [Apertura], [3 December 2026 9:30am UK time], [\[458, 488)],
      [Publicación], [4 December 2026], [\[428, 443)],
    )
    #v(5pt)
    #fine[La posición abarca desde el primer carácter del valor hasta el siguiente a su último carácter.]
  ], widths: (0.9fr, 1.1fr))
]

#slide[Perfil del solicitante y seguimiento][
  #cols([
    #point[Cuestionario inicial][La empresa describe su proyecto de eficiencia energética y declara que está registrada en el Reino Unido y que se presenta por su cuenta. La descripción se utiliza para recuperar ayudas relacionadas.]

    #point[Preguntas de seguimiento][Las preguntas se generan antes de la sesión. Durante la consulta, Funding Agent recupera las relacionadas con los requisitos pendientes. La empresa precisa que es pequeña y que venderá licencias a centros de datos.]
  ], [
    #crop("funding-perfil", "Descripción del proyecto en el formulario inicial de Funding Agent",
      y: 0.007, ratio: 0.23, image-ratio: 1534 / 1920)
    #v(8pt)
    #shot("funding-seguimiento", "Formulario con preguntas sobre el tamaño de la empresa, si es una universidad y su plan de comercialización")
    #v(5pt)
    #fine[Descripción inicial y preguntas de seguimiento en Funding Agent]
  ], widths: (0.93fr, 1.07fr))
]

#slide[Recuperación y ordenación de candidatas][
  #cols([
    #diagram("recomendacion", "Recuperación semántica, evaluación de elegibilidad y ordenación de candidatas")
  ], [
    #set text(size: 14.5pt)
    La distancia coseno mide la proximidad entre el vector del proyecto y los de los resúmenes. Sobre las candidatas recuperadas, el modelo contrasta cada requisito con las respuestas del solicitante.

    La puntuación combina un *75 % de afinidad temática* y un *25 % de elegibilidad*. La interfaz oculta las candidatas con un incumplimiento confirmado.
  ], widths: (2fr, 1fr))
]

#slide[Resultados de la recomendación][
  En la sesión de la pyme británica que desarrolla software de IA eficiente se evalúan *10 candidatas*. La lista muestra la puntuación combinada de afinidad y elegibilidad.

  #v(5pt)
  #align(center, block(width: 82%)[
    #crop("funding-resultados", "Ranking de Funding Agent con la ayuda de Innovate UK en segunda posición",
      y: 0.012, ratio: 0.295, image-ratio: 1226 / 1920)
  ])
  #v(9pt)
  #text(size: 14pt)[La ayuda «Increasing energy efficiency of AI systems strand one» queda *segunda*, con una puntuación combinada de *0,712 sobre 1*. Al seleccionarla, la empresa puede consultar los requisitos y sus fuentes.]
]

#slide[Evaluación preliminar de la elegibilidad][
  #cols([
    #box(inset: 9pt)[
      #kicker[Ayuda de Innovate UK para estudios de viabilidad]
      #v(4pt)
      #text(size: 17pt, weight: "bold", fill: marine)[Preliminarmente elegible]
    ]
    #v(8pt)
    #crop("funding-detalle", "Sección de Funding Agent con las evidencias de los requisitos pendientes, cumplidos y no aplicables",
      y: 0.66, ratio: 0.37, image-ratio: 2166 / 1920)
  ], [
    #point[Cumple][La convocatoria admite pymes registradas en el Reino Unido.]

    #point[No se aplica][El plan de comercialización se exige a organismos de investigación.]

    #point[Pendiente][Falta comparar el importe que quiere solicitar con el intervalo admitido en la primera fase.]
  ], widths: (0.92fr, 1.08fr))
]

#slide[Consulta sobre el importe subvencionable][
  #text(size: 15pt)[*Pregunta del solicitante.* ¿Cuánto puede pedir la empresa para un estudio de viabilidad en la primera fase de la ayuda de Innovate UK?]
  #v(10pt)
  #cols([
    #metric[£100.000–£500.000][Por proyecto en la fase de viabilidad]
  ], [
    #metric[£32 millones][Presupuesto de toda la convocatoria]
  ])
  #v(14pt)
  #align(center, shot("funding-cita",
    "Cita de Funding Agent en Eligibility summary con el intervalo para la primera fase y el enlace a UKRI",
    width: 92%))
  #v(8pt)
  #fine[El intervalo figura en «Eligibility summary» de la ficha de UKRI. El límite de £3 millones que aparece en el mismo pasaje corresponde a la segunda fase, de prototipado.]
]

#slide[Generación y verificación de respuestas][
  #cols([
    #diagram("consulta", "Recuperación de pasajes, comprobación de citas y decisión de responder o abstenerse")
  ], [
    #set text(size: 14.5pt)
    Funding Agent busca pasajes en la ficha seleccionada y en sus anexos propios. El generador local LFM3-1.7B redacta a partir de esos pasajes y vincula cada afirmación a una cita literal.

    El programa comprueba que la cita figura en el pasaje. d1-2B verifica si el pasaje respalda la afirmación y se aplica a la convocatoria. Si ninguna afirmación supera ambos controles, la aplicación se abstiene.
  ], widths: (2fr, 1fr))
]

#slide[Diseño de las pruebas por componente][
  #set text(size: 14pt)
  La evaluación mide por separado las tareas del prototipo con su configuración de modelos locales.

  #v(5pt)
  #data-table((0.82fr, 1.45fr, 1.75fr),
    [*Etapa*], [*Referencia de la prueba*], [*Qué cuenta como acierto*],
    [Rastreo], [Tres listados de referencia en directo.], [Recuperar los enlaces visibles en el mismo orden.],
    [Extracción], [24 pasajes anotados, 8 sin requisitos.], [Conservar las oraciones pertinentes y su origen.],
    [Búsqueda], [18 ayudas × 4 lenguas. BM25 frente a EmbeddingGemma.], [Situar la ayuda esperada primera entre 494 candidatas.],
    [Perfil y consulta], [48 decisiones, 12 perfiles de ordenación y 24 preguntas.], [Coincidir con la decisión anotada. Responder o abstenerse según la fuente.],
  )
  #v(9pt)
  #fine[Una referencia anotada fija de antemano qué debe recuperar o decidir el sistema. Por ejemplo, la prueba de extracción entrega el pasaje correcto y mide cuántas condiciones de ese pasaje se conservan.]
]

#slide[Panel comparativo y criterios de evaluación][
  #set text(size: 15pt)
  El panel aporta el mismo número de casos por fuente: BDNS, UKRI, Wellcome, Funding & Tenders, ACCIÓ y SPRI.

  #v(7pt)
  #data-table((0.88fr, 2.12fr),
    [*Prueba*], [*Diseño y criterio de evaluación*],
    [Recuperación], [Las mismas 18 convocatorias se buscan en castellano, inglés, catalán y euskera. BM25 y EmbeddingGemma ordenan las mismas 494 candidatas.],
    [Elegibilidad y seguimiento], [La decisión se contrasta con un perfil anotado. En el seguimiento se comprueba si la primera pregunta ayuda a aclarar el requisito pendiente.],
    [Consulta], [Se plantean 12 preguntas con respuesta documentada y 12 sin ella. Se revisan la respuesta, la abstención y la correspondencia de las citas con sus fuentes.],
  )
]

#slide[Descubrimiento de listados en directo][
  #cols([
    #metric[120 de 120][Fichas visibles recuperadas en el orden de referencia]
    #v(13pt)
    #point[Construcción de la referencia][En una sesión nueva de Chromium, se recogieron los enlaces visibles con selectores propios de cada portal. Crawlstr abrió los mismos listados sin esos selectores ni recorridos guardados.]
  ], [
    #set text(size: 14pt)
    #data-table((2fr, 1fr, 1fr),
      [*Portal*], [*Visibles*], [*Recuperadas*],
      [UKRI], [10], [10],
      [BDNS], [100], [100],
      [Research Ireland], [10], [10],
    )
    #v(9pt)
    #fine[El recuento corresponde a las fichas visibles al descubrir cada listado en directo.]
  ], widths: (1fr, 1.03fr))
]

#slide[Cobertura y procedencia de las evidencias][
  La prueba de extracción utilizó *24 pasajes ya localizados*. Ocho servían de control porque no contenían requisitos. En los demás se anotaron 31 oraciones pertinentes.

  #v(14pt)
  #grid(columns: (1fr, 1fr, 1fr), gutter: 15pt,
    box(metric[31 de 31][Oraciones pertinentes antes del filtro], inset: 9pt),
    box(metric[24 de 31][Oraciones pertinentes después del filtro], inset: 9pt),
    box(metric[77,4 %][Cobertura final \ Objetivo del 75 %], inset: 9pt),
  )
  #v(14pt)
  #point[Cómo se contó la cobertura][Una oración cuenta como recuperada si aparece completa en la evidencia guardada, incluso cuando comparte el pasaje con otras condiciones. Los bloques finales contenían 28 oraciones anotadas, 24 pertinentes y 4 ajenas al requisito, sin repeticiones literales dentro de un mismo caso.]

  #point[Procedencia documental][En la comprobación del catálogo se pudo identificar la ficha de origen y la posición del texto para todos los fragmentos revisados.]
]

#let bar(n, color) = grid(columns: (1fr, 24pt), gutter: 7pt, align: horizon,
  block(width: 100%, fill: wash, rect(width: n / 18 * 100%, height: 11pt, fill: color, stroke: none)),
  align(right, text(size: 13pt, str(n))),
)
#slide[Comparación de la recuperación multilingüe][
  #text(size: 14pt)[BM25 compara las palabras de la consulta y la ficha. EmbeddingGemma compara sus representaciones vectoriales. Se cuenta un *acierto en primera posición* si la convocatoria esperada aparece primera entre 494 candidatas.]
  #v(8pt)
  #grid(columns: (112pt, 1fr, 1fr), column-gutter: 22pt, row-gutter: 9pt, align: horizon,
    [*Lengua*], [*BM25*], [*EmbeddingGemma*],
    [Castellano], bar(3, shade), bar(15, marine),
    [Inglés], bar(10, shade), bar(14, marine),
    [Catalán], bar(4, shade), bar(8, marine),
    [Euskera], bar(2, shade), bar(6, marine),
  )
  #v(12pt)
  #text(size: 14pt)[Se evaluaron 18 consultas por lengua y método. En castellano, EmbeddingGemma situó la ayuda esperada en primer lugar en *15 de 18* consultas. En el conjunto de las cuatro lenguas acertó *43 de 72*, frente a *19 de 72* con BM25.]
]

#slide[Elegibilidad, ordenación y seguimiento][
  #cols([
    #metric[381 de 387][Primera pregunta vinculada al requisito pendiente \ 98,4 % (objetivo del 90 %)]
    #v(6pt)
    #fine[Se simuló un requisito pendiente por caso para comprobar qué preguntaba primero el sistema.]
    #v(9pt)
    #point[Orden de las recomendaciones][En los 12 casos del panel, la ayuda esperada quedó primera tanto con afinidad temática sola como al incorporar elegibilidad.]
  ], [
    #metric[12 de 12][Casos con datos insuficientes identificados]
    #v(6pt)
    #fine[Se comparó la decisión del modelo con la anotación de cada par de perfil y requisito.]
    #v(9pt)
    #point[Aplicación al perfil][Detectar qué datos faltan permite preguntar al solicitante por la condición concreta, como la cuantía que prevé solicitar.]
  ])
]

#slide[Exactitud de las respuestas y sus citas][
  #grid(columns: (1fr, 1fr, 1fr), gutter: 14pt,
    box(metric[10 de 12][Respuestas correctas cuando constaba el dato], inset: 8pt),
    box(metric[10 de 12][Abstenciones correctas cuando faltaba el dato], inset: 8pt),
    box(metric[47 de 47][Citas que coincidían en texto y dirección], inset: 8pt),
  )
  #v(12pt)
  #point[Cómo se midió][Se plantearon 12 preguntas con respuesta documentada y 12 sin ella. Se consideró una abstención cuando el sistema no devolvió ninguna afirmación verificada. Ambos grupos alcanzaron el *83,3 %*, por encima del mínimo del 80 %.]

  #point[Qué se comprobó en las citas][Las 14 respuestas emitidas incluyeron 47 citas. Todas coincidían con el texto y la dirección de la fuente.]
]

#slide[Grado de cumplimiento de los objetivos][
  #set text(size: 14pt)
  #text(size: 13pt)[Un objetivo específico se considera cumplido si alcanza todos sus criterios y parcial si alcanza solo algunos.]
  #v(6pt)
  #data-table((0.93fr, 1.94fr, 0.87fr),
    [*Objetivo*], [*Resultado*], [*Cumplimiento*],
    [OE1. Rastreo], [120 de 120 fichas visibles recuperadas en orden en tres portales.], [Cumplido],
    [OE2. Procedencia], [Ficha de origen y posición identificadas en todos los fragmentos comprobados.], [Cumplido],
    [OE3. Extracción], [24 de 31 oraciones pertinentes conservadas. Se alcanzó el criterio de cobertura de evidencias.], [Cumplimiento parcial],
    [OE4. Priorización y seguimiento], [Las 12 ayudas de referencia quedaron primeras. Preguntas vinculadas en 381 de 387 casos y 50 % de acierto en elegibilidad.], [Cumplimiento parcial],
    [OE5. Consulta con citas], [47 de 47 citas verificadas, 10 de 12 respuestas y 10 de 12 abstenciones correctas.], [Cumplido],
  )
]
#slide[Aportaciones del prototipo][
  #point[Rastreo reutilizable con modelos compactos en CPU][El modelo elige entre acciones concretas y Crawlstr guarda el recorrido validado. En las siguientes visitas, Playwright repite ese recorrido y recupera las nuevas fichas sin pedir al modelo que vuelva a explorar.]

  #v(12pt)
  #point[Esquema de atributos adaptado al portal][El prototipo propone etiquetas a partir de una muestra de resúmenes, valida su utilidad y guarda cada valor con su posición. En UKRI pudo distinguir las fechas de publicación, apertura y cierre.]

  #v(12pt)
  #point[Cuestionario generado a partir de las bases][Funding Agent formula preguntas a partir de los requisitos extraídos y reúne las que pueden resolverse con una misma respuesta. En cada búsqueda da prioridad a las que aclaran condiciones pendientes de varias ayudas candidatas.]

  #v(12pt)
  #point[Una fuente para revisar el requisito y la respuesta][La recomendación muestra el pasaje que sustenta cada valoración. La consulta recupera texto de la ficha y sus anexos, comprueba el respaldo de cada afirmación y enlaza la cita con el original.]
]

#pagebreak()
#v(1fr)
#align(center)[
  #text(size: 26pt, weight: "bold", fill: marine)[Gracias por su atención]
]
#v(1fr)
