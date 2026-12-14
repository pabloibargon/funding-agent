#import "../assets/figuras.typ": diagrama, ejemplo
= Extracción de campos y evidencias <campos>

Crawlstr incorpora al registro dos tipos de información (@extraccion).

- Los *atributos* recogen valores breves, como fechas e importes, y su posición en el resumen. Esta vía experimental permite distinguir las fechas de publicación, apertura y cierre. Sus resultados quedan fuera de la recomendación.
- Las *evidencias* conservan el pasaje que expresa una condición, sus excepciones y la fuente. Funding Agent las utiliza para evaluar el perfil.

En «las pequeñas empresas podrán recuperar hasta el 60 % del coste de los equipos», el atributo indica la intensidad máxima de la ayuda. El pasaje aclara a quién se aplica y sobre qué gasto se calcula. Ambos resultados se guardan en los metadatos. Si coinciden sus claves, prevalece la evidencia de la propiedad configurada.

#diagrama("extraccion", [Procesos de extracción de atributos y evidencias hasta su integración en el registro.]) <extraccion>

== Extracción de atributos

Cada portal puede describir sus convocatorias con campos distintos. El sistema descubre qué atributos se repiten en una muestra de resúmenes y utiliza ese esquema para extraer los valores del resto. La #link(<res-atributos>)[evaluación de atributos] compara este método con un esquema fijo.

#diagrama("atributos", [Proceso de descubrimiento y extracción de atributos.])

=== Descubrimiento del esquema

El proceso selecciona sin reemplazo hasta veinte registros de desarrollo con semilla 42. Para los diez primeros, como máximo, se pide al generador que proponga etiquetas respaldadas por el texto. Las variantes de cada etiqueta se normalizan y se registra en cuántas fichas ha sido propuesta. Cada esquema distinto se aplica al conjunto de desarrollo mediante el extractor GLiNER2.5 multilingüe, con un umbral de 0,50.

El modelo devuelve posiciones. El programa comprueba que esas posiciones delimitan el valor indicado en el resumen y construye un conjunto de intervalos por etiqueta. Para decidir si una etiqueta merece incorporarse al esquema se calculan cuatro proporciones.

#ejemplo([Ejemplo - campo propuesto para la ficha ADOPT de UKRI], [
#text(fill: rgb("#15516a"))[El generador recibe el resumen junto con una instrucción y un esquema JSON que limita la respuesta a pares de etiqueta y valor.]

```json
{
  "prompt": "Extract structured information from this text.\nDiscover the field names yourself.\nOnly extract information supported by the text.\nIgnore interface elements and navigation labels.\nReturn only JSON in the following format:\n{\"fields\": [{\"key\": \"...\", \"value\": \"...\"}]}\n\nText:\n... Full ADOPT Grant: Round 11 ...",
  "schema": {
    "type": "object",
    "properties": {"fields": {"type": "array", "items": {
      "type": "object",
      "properties": {"key": {"type": "string"}, "value": {"type": "string"}},
      "required": ["key", "value"], "additionalProperties": false
    }}},
    "required": ["fields"], "additionalProperties": false
  }
}

Respuesta JSON:
{"fields": [{"key": "Total fund", "value": "£5,000,000"}]}
```
])

La etiqueta propuesta se comprueba sobre el conjunto de desarrollo. Su presencia en una única ficha no basta para asegurar que se incorporará al esquema. Tras reunir y validar las propuestas de varios resúmenes, el resultado es una lista de atributos para la fuente.

#figure(table(
  columns: (0.95fr, 2.45fr, 0.8fr),
  table.header([Indicador], [Definición operativa], [Criterio]),
  [Descubrimiento $d$], [Proporción de resúmenes de propuesta que sugieren el campo.], [$d >= 0.20$],
  [Soporte $e$], [Proporción de fichas de desarrollo con al menos un valor.], [$e >= 0.75$],
  [Constancia $c$], [Frecuencia del valor más común entre las fichas con valor.], [$c < 0.85$],
  [Redundancia $r$], [Fracción de intervalos solapados con los de otra etiqueta.], [$r < 0.65$],
), caption: [Criterios de conservación de etiquetas en la configuración de Crawlstr.])

Dos intervalos del mismo resumen se consideran solapados cuando la longitud de su intersección dividida por la longitud de su unión alcanza 0,80. Si «plazo» y «fecha de cierre» señalan sistemáticamente los mismos caracteres, la redundancia será alta. Tras eliminar las etiquetas que incumplen los tres primeros criterios, se calcula para cada candidata la puntuación

$ q = d e (1-c) (1-r). $

Mientras queden etiquetas con redundancia excesiva se retira la de menor puntuación entre ellas y se recalculan las relaciones. La eliminación de una etiqueta puede hacer que otra deje de resultar redundante. Finalmente se vuelve a ejecutar la extracción con las etiquetas supervivientes como esquema conjunto y se repite la depuración.

El registro almacena los distintos valores normalizados de cada campo junto con sus apariciones literales. Un intervalo $[a,b)$ incluye el carácter de posición $a$ y termina justo antes de $b$. La ausencia de valor queda representada mediante un nulo. Así se distingue una propiedad que forma parte del esquema pero falta en una ficha de otra propiedad que nunca se ha seleccionado para la fuente.

== Extracción de evidencias por intervalos <intervalos>

Para localizar una propiedad configurada, como los criterios de elegibilidad, el sistema busca intervalos de texto (_spans_) en la ficha y sus anexos. Amplía cada intervalo para conservar el contexto y filtra los pasajes que servirán para #link(<perfil>)[evaluar el perfil].

#diagrama("evidencias", [Proceso de selección de fuentes y extracción de evidencias.])

=== Fragmentación y representación vectorial

La división se aplica al texto de cada sección HTML y al contenido de los documentos. El fragmentador identifica bloques lógicos mediante saltos de línea, signos de puntuación y viñetas; mantiene la introducción de una lista con su primer elemento. Agrupa bloques hasta un tamaño objetivo de 1500 caracteres. Si un bloque supera el límite de 2000, intenta dividirlo por oraciones y, si aún es necesario, por espacios o saltos de línea. Los intervalos son contiguos y no se solapan.

En los PDF se unen páginas consecutivas antes de fragmentar. Cada fragmento conserva la primera y la última página que ocupa, por lo que un requisito que cruza un límite de página puede permanecer unido. Los DOCX se procesan siguiendo el orden de su contenido y no disponen de números de página equivalentes. Las secciones y documentos distintos pueden repetir un mismo texto aunque sus fragmentos no se solapen.

Los textos distintos se envían al modelo de representación en lotes de hasta 32. Con EmbeddingGemma local se aplica el mismo prefijo documental a las consultas y a los pasajes; los servicios compatibles reciben el texto según su propia API. El cliente conserva una caché en memoria y devuelve los vectores en el orden de entrada. La medida de similitud entre dos vectores no nulos $u$ y $v$ es

$ s(u,v) = (u dot v) / (norm(u) norm(v)). $

La distancia utilizada por pgvector es $1-s(u,v)$. El sistema emplea esta geometría para recuperar resúmenes afines al proyecto, seleccionar fragmentos relacionados con una propiedad y localizar pasajes cercanos a una pregunta. El codificador configurado puede ser local o un servicio compatible; la configuración debe mantener la misma dimensión y modelo para los vectores que se comparan.

=== Selección y extracción de evidencias

Para cada propiedad configurada, la selección de fuentes sigue dos pasos:

1. Se codifica el nombre de la propiedad y se ordenan por distancia coseno los fragmentos HTML de la ficha. Por defecto se conservan hasta cuatro.
2. Se reúnen los documentos enlazados desde las secciones de esos fragmentos, se eliminan las repeticiones por identificador y se seleccionan hasta 27 fragmentos documentales con el mismo criterio.

La selección de secciones reduce el número de anexos que se procesan. Si se omite una sección, también se pierden los requisitos de los documentos que solo se enlazan desde ella.

Si el servicio de decisión no admite intervalos, el cliente evalúa las oraciones en lotes de ocho. Para segmentarlas reconoce puntuación y viñetas y respeta las abreviaturas. Si el lote excede el contexto, lo divide por la mitad hasta que quepa o quede una sola oración. Conserva las candidatas con puntuación superior a 0,30.

El cliente comprueba cada coincidencia en la fuente y recupera la oración completa. Si aparece una sola vez en el fragmento, incluye el bloque que la contiene si este no supera los 1200 caracteres. Conserva el identificador de fragmento, el título, la URL y las páginas disponibles.

#ejemplo([Ejemplo - intervalo de elegibilidad], [
#text(fill: rgb("#15516a"))[Para localizar una condición, el cliente envía el texto y el nombre del campo. El modelo devuelve el fragmento junto con sus posiciones y una puntuación.]

```json
{
  "model": "...",
  "state": "This competition is open to collaborations only.",
  "questions": {"extraction": {
    "type": "spans",
    "instructions": "Extraction of: Eligibility criteria",
    "max": 64
  }}
}

Respuesta:
{"answers": {"extraction": {"spans": [
  {"text": "This competition is open to collaborations only.",
   "span": [0, 48], "found": 0.9}
]}}}
```
])

=== Deduplicación y filtrado

Los textos *idénticos* se agrupan y conservan la puntuación máxima y todas las procedencias. Las paráfrasis quedan separadas porque una palabra puede cambiar una obligación.

Los umbrales configurables exigen una puntuación mínima de 0,39 para la detección y de 0,84 para la relevancia respecto de la propiedad buscada.

La #link(<agrupacion>)[comparación de estrategias de agrupación] analiza una versión anterior que también reunía enunciados por similitud semántica.

#ejemplo([Un requisito y dos menciones], [
Si el texto «La entidad debe disponer de un centro de actividad en Euskadi» aparece en la ficha y en un anexo, se conserva un solo representante con las dos procedencias. Si el anexo añade «en el que se instalará el equipo», la segunda redacción se mantiene separada. Esa precisión puede cambiar la evaluación del proyecto.
])

La #link(<res-evidencias>)[evaluación] distingue la coincidencia literal con un hecho de la cobertura de las oraciones que lo expresan.
