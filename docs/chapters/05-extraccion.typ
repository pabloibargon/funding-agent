#import "../assets/figuras.typ": diagrama
= Extracción de campos y evidencias

== Dos formas de representar la información

La frase «las pequeñas empresas podrán recuperar hasta el 60 % del coste de los equipos» admite varias lecturas útiles para el sistema. Un índice de intensidades puede almacenar «60 %» y su posición. La evaluación de un solicitante necesita además saber que se trata de un máximo, que afecta a pequeñas empresas y que se aplica a una partida concreta. La solución combina dos procedimientos de extracción que comparten el registro de destino.

El primero aprende qué campos aparecen con regularidad en los resúmenes de un portal. El segundo busca información sobre propiedades solicitadas explícitamente en la configuración, en particular los criterios de elegibilidad. En esta segunda vía entran en juego las fichas y los anexos, incluso cuando la condición apenas aparece en los resultados de búsqueda. El objeto de metadatos reúne los valores de ambas vías. Si dos claves coinciden, prevalece la extracción solicitada explícitamente.

#diagrama("extraccion", [Descubrimiento de campos en resúmenes y extracción de evidencias en fichas y anexos hasta su integración en el registro.]) <extraccion>

== Fragmentación y representación vectorial

La división en fragmentos se aplica por separado a cada sección HTML, página de PDF o cuerpo de DOCX. La ventana admite hasta 1500 caracteres. Cuando el texto continúa, el algoritmo busca un espacio o salto de línea en la segunda mitad de la ventana y retrocede 200 caracteres antes de iniciar la siguiente. La coincidencia entre ventanas conserva parte del contexto de las frases próximas al corte.

El tratamiento por página permite asociar directamente una cita a su número en el PDF. El solapamiento, a su vez, puede hacer que una condición aparezca dos veces. A efectos del almacenamiento, las dos apariciones permiten recuperar su contexto desde puntos distintos. A efectos de la recomendación, interpretarlas como dos obligaciones independientes introduciría una duplicación que conviene resolver durante la extracción.

Los textos distintos se envían a EmbeddingGemma en lotes de hasta 32. Se aplica el mismo prefijo documental a las consultas y a los pasajes. El cliente conserva una caché en memoria y devuelve los vectores en el orden de entrada. La medida de similitud entre dos vectores no nulos $u$ y $v$ es

$ s(u,v) = (u dot v) / (norm(u) norm(v)). $

La distancia utilizada por pgvector es $1-s(u,v)$. El sistema emplea esta geometría en tres escalas. Recupera resúmenes afines al proyecto, identifica pasajes cercanos a una pregunta y propone pares de enunciados que podrían contener información repetida. La decisión que se toma después de calcular la similitud es distinta en cada escala.

== Descubrimiento del esquema por fuente

El proceso selecciona sin reemplazo hasta veinte registros de desarrollo con semilla 42. Para los diez primeros, como máximo, se pide al generador que proponga etiquetas respaldadas por el texto. Las variantes de cada etiqueta se normalizan y se registra en cuántas fichas ha sido propuesta. Cada esquema distinto se aplica al conjunto de desarrollo mediante el extractor GLiNER2.5 multilingüe, con un umbral de 0,50.

El modelo devuelve posiciones. El programa comprueba que esas posiciones delimitan el valor indicado en el resumen y construye un conjunto de intervalos por etiqueta. Para decidir si una etiqueta merece incorporarse al esquema se calculan cuatro proporciones.

#figure(table(
  columns: (0.95fr, 2.45fr, 0.8fr),
  table.header([Indicador], [Definición operativa], [Criterio]),
  [Descubrimiento $d$], [Proporción de resúmenes de propuesta que sugieren el campo.], [$d >= 0.20$],
  [Soporte $e$], [Proporción de fichas de desarrollo con al menos un valor.], [$e >= 0.75$],
  [Constancia $c$], [Frecuencia del valor más común entre las fichas con valor.], [$c < 0.85$],
  [Redundancia $r$], [Fracción de intervalos solapados con los de otra etiqueta.], [$r < 0.65$],
), caption: [Criterios de conservación de etiquetas en la configuración de Crawlstr.])

#pagebreak(weak: true)
Dos intervalos del mismo resumen se consideran solapados cuando la longitud de su intersección dividida por la longitud de su unión alcanza 0,80. Si «plazo» y «fecha de cierre» señalan sistemáticamente los mismos caracteres, la redundancia será alta. Tras eliminar las etiquetas que incumplen los tres primeros criterios, se calcula para cada candidata la puntuación

$ q = d e (1-c) (1-r). $

Mientras queden etiquetas con redundancia excesiva se retira la de menor puntuación entre ellas y se recalculan las relaciones. La eliminación de una etiqueta puede hacer que otra deje de resultar redundante. Finalmente se vuelve a ejecutar la extracción con las etiquetas supervivientes como esquema conjunto y se repite la depuración.

El registro almacena los distintos valores normalizados de cada campo junto con sus apariciones literales. Un intervalo $[a,b)$ incluye el carácter de posición $a$ y termina justo antes de $b$. La ausencia de valor queda representada mediante un nulo. Así se distingue una propiedad que forma parte del esquema pero falta en una ficha de otra propiedad que nunca se ha seleccionado para la fuente.

== De los segmentos a los enunciados

Para extraer una propiedad configurada, Crawlstr prepara el resumen, los fragmentos de todas las secciones y los de cada documento enlazado, visitando una sola vez cada identificador documental dentro del registro. La selección de un subconjunto por similitud o por enlaces se estudia como variante experimental en el capítulo 8.

El cliente intenta primero solicitar intervalos de texto al servicio de decisión. Cuando el servidor indica que esa operación no está disponible, utiliza decisiones por oración. La segmentación reconoce signos de cierre, espacios y comienzos probables de frase y protege una lista de abreviaturas. El procedimiento alternativo comienza con lotes de ocho oraciones. Ante un error de longitud de contexto reduce a la mitad el tamaño del lote y vuelve a intentarlo mientras haya más de una oración. Conserva los candidatos con una puntuación superior a 0,30.

Cada coincidencia se valida contra el texto y se amplía hasta los límites de la oración que la contiene. Varias coincidencias que generan el mismo intervalo dentro de la fuente se reúnen y se mantiene la mayor puntuación de detección. El resultado contiene el texto, el identificador de fragmento y la procedencia. En los documentos se registran también el título, la URL y las páginas disponibles.

#pagebreak(weak: true)
== Agrupación y filtrado por relevancia

El sistema intenta resolver la redundancia sin reescribir los enunciados. Para cada uno localiza hasta diez vecinos con similitud coseno de al menos 0,60. Los productos de vectores normalizados se calculan en bloques de 256 filas. Después de unificar los pares simétricos se omiten las parejas de una misma fuente y un mismo fragmento identificado, incluidas las oraciones del propio resumen. La versión que introduce esta última optimización se analiza por separado en los resultados.

El modelo compara los enunciados A y B con tres opciones. Puede preferir A porque contiene lo esencial de B, preferir B por la razón inversa o conservar ambos. Cuando la suma de las puntuaciones de las dos primeras alternativas alcanza 0,70 se establece una relación dirigida desde la opción preferida hacia la otra. Esta distinción permite representar que una oración específica recoge el contenido de una general y añade una condición.

La selección de representantes es voraz. En cada paso se elige el enunciado que cubre más elementos todavía disponibles. Los empates se resuelven por la suma de las puntuaciones de cobertura, la confianza de detección, la longitud y el orden original. Se retiran el representante y sus vecinos cubiertos directamente. Cada grupo conserva los textos subordinados y su procedencia. Este procedimiento evita deducir automáticamente que A cubre C por el hecho de que A cubra B y B cubra C.

Por último, el modelo valora la relevancia de cada grupo para la propiedad solicitada. El criterio de descarte es una puntuación de irrelevancia igual o superior a 0,70. El umbral es deliberadamente asimétrico respecto del que se exige después para excluir a un candidato. Aquí se decide qué material llegará a examinarse. En la aplicación se decide si una oportunidad dejará de mostrarse.

Un ejemplo ayuda a entender el efecto de esta separación. Si el resumen indica que pueden participar pymes y la ficha repite esa condición y añade la obligación de disponer de una oficina en la comarca, hay dos hechos y tres menciones. El sistema intenta reunir las dos menciones de la categoría de empresa y conservar por separado el requisito territorial. Cada hecho podrá motivar una pregunta distinta.
