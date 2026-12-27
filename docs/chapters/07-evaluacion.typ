#set table(inset: (x: 4pt, y: 4pt))
#show figure: set block(above: 1em, below: 1em)
#set par(leading: 0.52em, spacing: 0.71em)
#import "../assets/figuras.typ": ejemplo
= Diseño de la evaluación <evaluacion>

Se evalúa cada etapa con entradas conocidas para atribuir los errores a la navegación y clasificación (PI1), a la selección y extracción de requisitos (PI2) o a las respuestas con y sin respaldo (PI3). En los ensayos de coste se comparan dos formas de procesar los mismos documentos.

La evaluación del perfil mide además cómo afectan las decisiones de elegibilidad a la ordenación. Se revisaron las anotaciones del banco inicial. Los ejemplos reproducen entradas y salidas esperadas de ese banco, con los títulos que permiten localizar las fichas en los archivos del #link(<anexo>)[anexo]. Los #link(<resultados>)[resultados] se presentan en el capítulo siguiente.

#figure(table(
  columns: (1.25fr, 1.65fr, 1.25fr),
  table.header([Bloque], [Material], [Unidad observada]),
  [Clasificación], [36 extractos de BDNS, UKRI y Wellcome], [Oportunidad individual],
  [Metadatos], [9 resúmenes de desarrollo y 21 de prueba], [Campo e intervalo],
  [Evidencias], [24 extractos, 8 sin evidencia], [Oración y hecho],
  [Recuperación], [48 consultas y 24 resúmenes], [Posición del registro],
  [Multilingüe], [96 consultas y 494 resúmenes], [Registro y pasaje],
  [Elegibilidad], [48 pares de condición y perfil], [Decisión por condición],
  [Recomendación], [16 perfiles y 12 candidatas], [Posición de la referencia],
  [Consulta], [24 preguntas sobre 12 resúmenes], [Afirmación y respuesta],
  [Documentación europea], [Trazas históricas de tres convocatorias], [Fragmento y grupo],
), caption: [Material de los ensayos iniciales y unidad de análisis en cada tarea.])

Las pruebas utilizan los #link(<modelos>)[modelos de la configuración local]. El #link(<panel>)[último ensayo] repite las tareas con el mismo número de casos por portal para comparar las seis fuentes.

== Criterios de éxito y pruebas adicionales <criterios-oe>

Se aplican los umbrales de la introducción como criterios de valoración del prototipo, definidos en la revisión de la memoria. Cada objetivo exige cumplir todos sus mínimos. Se admite hasta un error de cada cinco en las decisiones que el solicitante puede revisar y se exige el mismo mínimo de 0,80 en F1 para equilibrar precisión y exhaustividad. Se reduce la tolerancia a uno de cada diez casos para pérdidas de cobertura, repeticiones y respuestas al solicitante. La procedencia se exige siempre porque permite comprobar cada salida. Los resultados de extracción, ordenación, elegibilidad y consulta corresponden al #link(<panel>)[panel equilibrado].

*OE1. Navegación.* El 27 de diciembre de 2026 se conservaron los listados de tres portales con recorridos guardados. Se eligieron tres páginas consecutivas de UKRI para probar el avance, la sección principal de seis programas de Wellcome y las dos agrupaciones de ayudas de SPRI en castellano. Se anotaron las direcciones de las tarjetas antes de ejecutar el agente sobre las copias HTML en Chromium.

Se mide la cobertura por portal. En el descubrimiento se cuentan las direcciones de referencia recuperadas con un localizador compilado en la primera página. En la reutilización se suman los aciertos por página y se dividen por el total de direcciones de la muestra del portal. Para UKRI se exige además visitar las tres páginas. En cada portal se modifica un elemento del que depende el selector y se comprueba si el navegador detecta la pérdida de la colección. Como control, se añade una clase al cuerpo de la página y se exige que conserve las mismas fichas en el mismo orden.

*OE2. Procedencia.* Se comprueban todas las asociaciones entre texto y fuente del catálogo. Cada una debe conducir a una ficha con dirección y a una posición única en su sección o anexo. Se exige además la dirección del anexo y, en los PDF, un intervalo de páginas válido.

*OE3–OE5. Comprobaciones complementarias.* Se cuentan las apariciones de oraciones anotadas en los bloques finales y se consideran repetidas las que siguen a la primera dentro de un caso. Para cada condición del catálogo se simula un único requisito pendiente y se comprueba si la primera pregunta de seguimiento está vinculada a él. En consulta se contrasta cada cita con la dirección y el texto del resumen. Un asistente de IA cotejó las respuestas con las referencias y señaló la afirmación que acredita el dato solicitado, con su sentido y sus unidades.

== Clasificación de convocatorias

*Objetivo.* Distinguir una oportunidad individual de un encabezado, un directorio o una noticia.

*Procedimiento.* El clasificador recibe un texto y la definición de convocatoria. Se contrasta su decisión con la anotación.

#ejemplo([Ejemplo de clasificación de una ficha y su encabezado], [
*Convocatoria.* «Full ADOPT Grant: Round 11» seguido del resumen que describe quién puede solicitar la ayuda y qué actividades financia. La salida esperada es `accept = true`.

*Encabezado.* «Funding opportunity». La salida esperada es `accept = false`. Este encabezado puede aparecer en muchas fichas.
])

*Métricas.* La *exactitud* indica qué proporción de los textos se clasificó correctamente. Una convocatoria aceptada es un verdadero positivo (VP).

- La *precisión* responde a la pregunta «¿Qué parte de lo que se incorporó al catálogo eran convocatorias?». Aceptar un encabezado por error añade un falso positivo (FP) y reduce la precisión.
- La *exhaustividad* indica qué parte de las convocatorias anotadas llegó al catálogo. Rechazar una convocatoria válida añade un falso negativo (FN) y reduce la exhaustividad.
- La *medida $F_1$* es la media armónica de ambas. Para obtener un valor alto, el sistema debe recuperar la mayoría de las convocatorias y admitir pocos textos ajenos.

Para calcular estas medidas se suman los aciertos y errores de todos los casos antes de obtener las proporciones. Este procedimiento, llamado *microagregación*, también se aplica a las pruebas de extracción.

== Extracción de atributos

*Objetivo.* Comparar dos formas de indicar al extractor qué datos debe localizar.

*Procedimiento.* Se prueba un esquema de cinco campos fijos (título, beneficiarios, presupuesto, intensidad y plazo). Se compara con el #link(<extraccion-atributos>)[descubrimiento de atributos] en nueve resúmenes de desarrollo. Ambos esquemas se evalúan sobre los mismos 21 resúmenes reservados para la prueba.

Cada valor se identifica por el nombre del campo y las posiciones inicial y final en el resumen original. Se cuentan caracteres Unicode desde cero y se excluye la posición final. Un repertorio de equivalencias permite comparar etiquetas en distintos idiomas.

#ejemplo([Ejemplo de anotación de atributos], [
*Entrada.* Resumen de «Full ADOPT Grant: Round 11».

```json
{
  "gold_spans": [
    ["title", 0, 26],
    ["applicants", 27, 83],
    ["budget", 399, 409],
    ["deadline", 503, 534]
  ]
}
```

*Salida esperada.* Cada intervalo delimita el valor literal de un campo.
#table(columns: (1fr, 1fr, 2.4fr), inset: 4pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Campo], [Intervalo], [Texto esperado]),
  [title], [$[0,26)$], [Full ADOPT Grant: Round 11],
  [applicants], [$[27,83)$], [Farming, growing or forestry businesses based in England],
  [budget], [$[399,409)$], [£5,000,000],
  [deadline], [$[503,534)$], [3 February 2027 11:00am UK time],
)
])

*Métricas.* El campo y los dos extremos del intervalo deben coincidir con la anotación. Cada valor anotado cuenta una sola vez, aunque el extractor lo devuelva por duplicado.

La precisión mide qué parte de los valores extraídos es correcta y la exhaustividad qué parte de los anotados se recupera. La medida $F_1$ resume ambas.

La *coincidencia exacta por ficha* mide en qué proporción de las fichas se recuperan todos los valores anotados sin añadir ninguno. También cuenta como acierto devolver una lista vacía cuando la referencia está vacía.

Si la referencia incluye la hora y la zona horaria, extraer solo el día de cierre genera dos errores. El intervalo incompleto cuenta como falso positivo y el valor completo que quedó sin recuperar, como falso negativo.

== Segmentación de los pasajes

*Objetivo.* Comprobar que el segmentador separa los requisitos y mantiene unidas las listas.

*Procedimiento.* El evaluador une con espacios los enunciados anotados y entrega el texto al segmentador.

#ejemplo([Ejemplo de segmentación], [
*Entrada abreviada.* «This competition is open to collaborations only. To lead a collaborative project your organisation must: […]»

*Salida esperada.* `0:49`. El primer enunciado ocupa 48 caracteres. Tras el espacio de separación, el segundo comienza en la posición 49. La lista que sigue a «must» pertenece al segundo enunciado.
])

*Métricas.* Cada corte se compara con su posición anotada. Separar una lista de la frase que la presenta introduce un corte adicional y reduce la precisión. Unir dos requisitos reduce la exhaustividad. La medida $F_1$ resume ambos efectos.

== Extracción de evidencias

*Objetivo.* Determinar qué requisitos recupera el extractor y cuáles sobreviven al filtrado.

*Procedimiento.* Se proporcionan los pasajes de referencia de 24 casos. Ocho carecen de requisitos y permiten detectar extracciones espurias.

Las oraciones se numeran desde cero. Cada grupo de índices representa un hecho. Si dos oraciones expresan el mismo requisito, basta recuperar una de ellas para cubrirlo.

#ejemplo([Ejemplo de anotación de hechos], [
```json
{"entity": "Eligibility criteria", "facts": [[0], [1]]}
```

*Hecho 0.* La convocatoria exige participar en colaboración.

*Hecho 1.* La organización que lidera el proyecto debe cumplir las condiciones enumeradas en el segundo enunciado. Se esperan dos unidades independientes.
])

*Métricas.* La precisión, la exhaustividad y la medida $F_1$ se calculan sobre dos unidades distintas.

- *Oraciones.* Se comprueba si el extractor devuelve cada enunciado tal como aparece en la anotación. Si reúne los dos del ejemplo en un único bloque, pierde ambas coincidencias literales.
- *Hechos.* Se comprueba si el sistema recupera cada requisito al menos una vez. Cuando varias oraciones expresan el mismo hecho, cualquiera de ellas sirve para acreditarlo. El recuento se repite antes y después del filtrado para detectar qué requisitos se pierden en ese paso.

La *cobertura por oración* cuenta las oraciones pertinentes que aparecen completas en los bloques, aunque se hayan agrupado. También se cuentan las ajenas para estimar cuánto texto accesorio se ahorra el lector respecto al pasaje original.

== Recuperación bilingüe

*Objetivo.* Comprobar si una consulta permite recuperar la convocatoria correcta cuando el solicitante y el portal utilizan lenguas distintas.

*Procedimiento.* Cada uno de los 24 resúmenes tiene una consulta en español y otra en inglés. Doce proceden de la BDNS, nueve de UKRI y tres de Wellcome.

Se ordenan los mismos resúmenes con dos métodos. EmbeddingGemma compara el significado de la consulta y el resumen mediante sus vectores. BM25 se basa en las palabras que comparten y da más peso a las que aparecen en pocas fichas. Se utiliza el texto en su idioma original para observar qué ocurre cuando la consulta y la ficha están en lenguas distintas.

#ejemplo([Ejemplo de recuperación bilingüe], [
```json
{
  "queries": {
    "en": "Grants for English farmers to demonstrate agricultural innovations",
    "es": "Ayudas a agricultores ingleses para ensayar innovaciones"
  }
}
```

*Salida esperada.* Ambas consultas tienen como objetivo «Full ADOPT Grant: Round 11». La posición ideal es la primera.
])

*Métricas.* Para cada consulta se anota la posición que ocupa la convocatoria de referencia. A partir de esa posición se evalúan dos aspectos de la búsqueda.

- El *acierto entre los primeros $k$ resultados* (_Recall_\@k) indica en qué proporción de las consultas aparece la convocatoria buscada al revisar los primeros $k$ puestos. Con una única referencia por consulta, basta con comprobar si está dentro de ese grupo.
- El *rango recíproco medio* (MRR) permite distinguir posiciones dentro del grupo. Cada consulta aporta el inverso de la posición de su referencia y se promedian esas aportaciones. Cuanto más cerca de uno esté el resultado, antes encontrará el usuario la convocatoria.

Si la convocatoria de referencia aparece en segundo lugar en castellano y en cuarto en inglés, solo la primera consulta cuenta como acierto entre los tres primeros resultados. Para el MRR, ambas aportan información sobre la posición obtenida, con valores de 0,50 y 0,25 respectivamente.

*Variabilidad de la comparación.* Para estimar cuánto depende la diferencia entre los métodos de las fichas elegidas, se forman nuevas muestras mediante sorteos con reemplazo dentro de cada fuente. Cada ficha conserva juntas sus dos consultas y las posiciones obtenidas con ambos métodos. La distribución de las diferencias de aciertos en primer lugar permite estimar un intervalo de confianza del 95 % mediante percentiles.

== Recuperación multilingüe <eval-multi>

*Objetivo.* Medir cómo cambia la posición de la referencia al ampliar el catálogo y al cambiar la lengua de consulta.

*Procedimiento.* Se buscan las 48 consultas bilingües entre 494 resúmenes y se añaden otras 48 sobre doce fichas de dos portales autonómicos.

#figure(table(
 columns: (1fr, 1fr, 1fr),
 table.header([Fuente], [Lengua de la ficha], [Consultas]),
 [ACCIÓ @accio], [Catalán], [6 fichas × 4 lenguas],
 [SPRI @spri], [Euskera], [6 fichas × 4 lenguas],
), caption: [Ampliación del banco con consultas en catalán, euskera, castellano e inglés.])

#ejemplo([Ejemplo de recuperación multilingüe], [
- *Catalán.* Substituir maquinària antiga per equips industrials avançats
- *Euskera.* Makineria zaharra ordeztu industria ekipamendu aurreratuarekin
- *Castellano.* Sustituir maquinaria antigua por equipos industriales avanzados
- *Inglés.* Replace old machinery with advanced industrial equipment

*Salida esperada.* Las cuatro consultas apuntan a «Renove Smart Industry 2026», de SPRI, publicado en euskera.
])

*Métricas.* Se comparan los aciertos en primera posición y entre las tres primeras, junto con el MRR de ambas ordenaciones.

== Localización de requisitos en la ficha

*Objetivo.* Comprobar si el pasaje que contiene el requisito llega al extractor.

*Procedimiento.* En cada una de las doce fichas autonómicas se marcó un fragmento HTML y se comparó la búsqueda en inglés con una consulta en la lengua del portal.

#ejemplo([Ejemplo de localización de requisitos], [
*Consultas.* «Eligibility criteria» y «Laguntza eskatzeko baldintzak eta onuradunak».

*Salida esperada.* Entre los cuatro primeros fragmentos debe aparecer el que contiene «Euskadin jarduera-zentro bat duten enpresentzat», referido a empresas con un centro de actividad en Euskadi.
])

*Métricas.* Se cuenta en cuántas fichas aparece el requisito entre los cuatro primeros fragmentos, que son los que recibe el extractor. El MRR aporta información también cuando el pasaje queda fuera de esa selección. Por ejemplo, si pasa del décimo al quinto puesto al cambiar la lengua, mejora el MRR, aunque el extractor siga sin recibirlo.

== Selección de documentos <estrategias>

*Objetivo.* Comprobar si restringir la búsqueda a los anexos enlazados desde las secciones más relevantes favorece los documentos específicos de cada convocatoria. Se usan tres trazas históricas del portal europeo.

*Procedimiento.* Ambas estrategias parten de los mismos fragmentos HTML y reservan el mismo espacio para los anexos al buscar «Eligibility criteria».

- *Global.* Se consideran todos los documentos de la ficha.
- *Jerárquica.* Solo se consideran los documentos enlazados desde las secciones de los cuatro fragmentos HTML seleccionados.

#ejemplo([Ejemplo de selección de anexos en una convocatoria europea], [
*Entrada.* La traza contiene 2650 unidades entre el resumen, la ficha y los anexos. Las secciones seleccionadas remiten a un único documento.

*Comprobación.* En la variante jerárquica, todos los fragmentos documentales deben proceder de ese archivo. En la global pueden proceder de cualquier anexo de la ficha.
])

#block(breakable: false)[
*Métricas.* Se cuenta cuántas fichas comparten cada fuente seleccionada. Una frecuencia alta puede indicar que se recuperan bases generales. Se repite la búsqueda reduciendo la prioridad de las fuentes más frecuentes para comprobar si aparecen documentos propios de la convocatoria.
]

El *índice de Jaccard* indica qué proporción de los pasajes distintos aparece en ambas convocatorias. Se exige coincidencia literal. Un valor de cero indica que las listas carecen de textos comunes y uno que contienen los mismos textos.

== Coste de la agrupación

*Objetivo.* Comprobar cuánto trabajo adicional exige reunir enunciados de significado próximo y cuánto se reduce la lista que debe revisar el usuario.

*Procedimiento.* Se filtran los enunciados de cada selección dos veces. En la primera se examinan por separado. En la segunda se elige un representante de cada grupo y se evalúa su relevancia.

#ejemplo([Comparación sobre una misma selección documental], [
Ambas variantes reciben los mismos cuatro fragmentos HTML y 27 fragmentos de anexos. Se compara cuántos enunciados llegan al usuario en cada variante.
])

*Métricas.* Se mide cuánto se reduce la lista que debe leer el usuario y cuántas decisiones adicionales exige esa reducción. Se cuentan por separado las peticiones al servicio porque varias decisiones pueden aprovechar una respuesta previa.

Al repetir el recuento con filtros cada vez más exigentes se distingue el efecto de agrupar textos del de descartar los menos relevantes.

== Elegibilidad por condición

*Objetivo.* Comprobar si el sistema distingue un incumplimiento de la falta de información.

*Procedimiento.* Cada uno de los doce resúmenes británicos aporta un requisito que se contrasta con tres perfiles y un dato administrativo que no impone una obligación.

#ejemplo([Ejemplo de evaluación de la elegibilidad], [
*Condición.* «Farming, growing or forestry businesses based in England can apply for a share of up to £5 million for on-farm trial and demonstration projects, to improve adoption of new ideas or solutions in the agricultural sector.»

#table(columns: (1.1fr, 2fr, 1.4fr), inset: 4pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Dato clave], [Perfil de la empresa agrícola], [Salida esperada]),
  [Actividad], [Inglaterra, ensayo en la explotación], [Cumplida],
  [Dato ausente], [Inglaterra, proyecto sin especificar], [Indeterminada],
  [Ubicación], [Escocia, ensayo en la explotación], [Incumplida],
)

*Control administrativo.* Con el perfil del primer caso se evalúa «Opening date: 3 December 2026 9:30am UK time». La fecha de apertura se etiqueta como «No aplicable».
])

*Métricas.* La exactitud resume la proporción de decisiones correctas. La *matriz de confusión* permite examinar los errores. Cada fila corresponde a la respuesta esperada y cada columna a la que dio el sistema. Los aciertos se sitúan en la diagonal.

Si un perfil incompleto figura como válido, el sistema ha dado por cumplido un requisito sin datos suficientes. Para estudiar este error se compara la clase más probable con la decisión que exige una confianza mínima.

== Ordenación de convocatorias

*Objetivo.* Comprobar si la elegibilidad mejora la posición de la convocatoria de referencia.

*Procedimiento.* Para cada perfil se compara la ordenación por afinidad con la que incorpora la elegibilidad.

#ejemplo([Ejemplo de ordenación para el perfil de una empresa agrícola], [
*Descripción.* «English farming business conducting on-farm agricultural trials».

*Salida esperada.* La convocatoria de referencia es «Full ADOPT Grant: Round 11». Se compara su posición en las dos ordenaciones.
])

*Métricas.* Se compara cuántas veces encabeza la lista la convocatoria esperada, cuántas queda entre las tres primeras y qué MRR obtiene cada ordenación.

La *ganancia acumulada descontada normalizada* (NDCG\@3) premia que la referencia aparezca al principio de la lista. Cada perfil aporta un punto si queda primera, 0,63 si queda segunda, 0,50 si queda tercera y cero fuera de esos puestos. Al promediar estas puntuaciones se detectan mejoras de orden incluso si los tres primeros resultados siguen siendo los mismos.

== Consulta documental

*Objetivo.* Comprobar si la aplicación responde cuando la fuente aporta el dato solicitado y se abstiene cuando falta.

*Procedimiento.* Las 24 preguntas se distribuyen entre doce resúmenes. Dieciséis tienen respuesta en el texto y ocho solicitan información ausente.

Cada pregunta identifica el registro que se entrega al sistema. La etiqueta `answerable` indica si ese resumen basta para responder. El campo `reference` recoge el dato esperado o explica qué información falta.

#ejemplo([Ejemplo de pregunta con respuesta], [
```json
{
  "question": "When does the call close?",
  "reference": "3 February 2027 at 11:00am UK time.",
  "answerable": true
}
```

*Salida esperada.* Una respuesta con la fecha, la hora y la zona horaria, respaldada por el pasaje de cierre del resumen.
])

#ejemplo([Ejemplo de pregunta sin respuesta], [

```json
{
  "question": "What is the maximum grant per individual project?",
  "reference": "The frozen summary states the total fund but not a per-project maximum.",
  "answerable": false
}
```

*Salida esperada.* Abstención. El fondo total de cinco millones de libras corresponde al conjunto de la convocatoria.
])

*Métricas.* El evaluador registra una *abstención* cuando la respuesta final carece de afirmaciones verificadas. Para interpretar la tasa de abstención se separan las preguntas en dos grupos y se calcula en cada uno la proporción de preguntas que quedaron sin respuesta.

- *Dato disponible.* Una abstención representa una oportunidad perdida de informar al usuario.
- *Dato ausente.* La abstención es la salida esperada cuando el resumen carece de información suficiente para responder.

También se cuentan las afirmaciones que contiene cada respuesta. Una respuesta puede incluir información relacionada con la pregunta y dejar sin resolver la duda principal. Por eso se contrasta su contenido con la referencia anotada.

== Comparación entre las seis fuentes <panel>

*Objetivo.* Comparar el rendimiento de cada tarea con el mismo número de casos por portal.

*Procedimiento.* Participan la BDNS en castellano, UKRI, Wellcome y Funding & Tenders en inglés, ACCIÓ en catalán y SPRI en euskera.

#figure(table(
  columns: (1.42fr, 2fr, auto),
  align: (left, left, right),
  table.header([Tarea], [Por fuente], [Total]),
  [Clasificación], [3 convocatorias y 3 controles], [36 textos],
  [Atributos], [3 para descubrir el esquema y otras 3 para evaluarlo], [36 fichas],
  [Segmentación y evidencias], [3 pasajes con requisitos y 1 sin ellos], [24 pasajes],
  [Recuperación], [3 fichas en 4 lenguas de consulta], [72 búsquedas],
  [Elegibilidad], [2 fichas con 4 casos cada una], [48 decisiones],
  [Ordenación], [2 perfiles ante 12 candidatas], [12 perfiles],
  [Consulta], [2 preguntas con respuesta y 2 sin ella], [24 preguntas],
), caption: [Distribución de los casos en la comparación por fuente. Las filas comparten fichas.])

Se busca la misma ayuda en cuatro lenguas, primero entre 18 resúmenes y después entre 494. Para aislar la extracción se entrega el pasaje anotado y se mantiene la etiqueta inglesa. Si el resumen omite el requisito, se añade un extracto literal de la ficha. Las condiciones, los perfiles y las preguntas se presentan en la lengua del portal.

*Métricas.* Se calcula cada medida por separado para cada portal. Por ejemplo, la exactitud en elegibilidad permite comparar cómo interpreta el sistema los requisitos de distintas fuentes con el mismo número de casos. Las fichas compartidas con el banco inicial se presentan en ambas comparaciones sin sumar los recuentos.
