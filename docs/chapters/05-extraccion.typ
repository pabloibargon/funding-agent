#import "../assets/figuras.typ": diagrama, ejemplo
= Extracción de campos y evidencias

Tras el rastreo y el almacenamiento de las fuentes, se extrae y consolida la información de cada convocatoria mediante dos procesos diferenciados. El primero descubre atributos a partir de los resúmenes de un portal y extrae sus valores. Esta vía experimental permite distinguir, por ejemplo, las fechas de publicación, apertura y cierre. La correspondencia entre los atributos descubiertos y los campos de referencia sigue siendo limitada. El motor de recomendación prescinde de estos atributos. El segundo localiza intervalos de texto relevantes en las fichas y los documentos para construir evidencias de propiedades configuradas, como los criterios de elegibilidad. Estas evidencias sí se utilizan para evaluar las convocatorias frente al perfil del solicitante.

La diferencia está en la información que se conserva. Un atributo puede identificar una fecha o un importe y señalar su posición en el resumen. Una evidencia puede recoger una condición completa, con sus excepciones y su procedencia. Por ejemplo, ante «las pequeñas empresas podrán recuperar hasta el 60 % del coste de los equipos», el valor «60 %» identifica una intensidad, mientras que el pasaje permite saber a quién se aplica y sobre qué coste. Ambas vías se integran en los metadatos del registro. Si coinciden sus claves, prevalece la extracción de la propiedad configurada.

#diagrama("extraccion", [Procesos de extracción de atributos y evidencias hasta su integración en el registro.]) <extraccion>

== Extracción de atributos

La extracción de atributos busca identificar información que aparece de forma recurrente en los resúmenes de una fuente sin exigir un esquema definido de antemano. Primero se proponen nombres de atributos y se comprueba su utilidad sobre varias convocatorias. Después se aplica el esquema conservado a los resúmenes para obtener valores y sus posiciones. El proceso es experimental y sus resultados se analizan en el capítulo de resultados.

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

== Extracción de evidencias por intervalos

El segundo proceso parte de propiedades indicadas en la configuración, como «criterios de elegibilidad». En lugar de buscar valores breves en el resumen, localiza intervalos de texto (_spans_) en las secciones de la ficha y en sus documentos enlazados. Estos intervalos se amplían para conservar el contexto necesario, se agrupan y se filtran. El resultado mantiene la procedencia de cada pasaje y sirve como evidencia para la evaluación de elegibilidad descrita en el capítulo siguiente.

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

El resumen se utiliza para descubrir campos, pero no se incluye en esta vía de extracción de evidencias. Seleccionar primero las secciones limita el número de anexos y fragmentos que deben examinarse. También introduce un punto de pérdida: una condición no llegará al extractor si su sección o el enlace a su documento quedan fuera de la selección.

El cliente intenta primero solicitar intervalos de texto al servicio de decisión. Cuando el servidor indica que esa operación no está disponible, utiliza decisiones por oración. La segmentación reconoce signos de cierre, comienzos probables de frase y viñetas, y protege una lista de abreviaturas. El procedimiento alternativo comienza con lotes de ocho oraciones. Ante un error de longitud de contexto reduce a la mitad el tamaño del lote y vuelve a intentarlo mientras haya más de una oración. Conserva los candidatos con una puntuación superior a 0,30.

Cada coincidencia se valida contra el texto y se amplía hasta los límites de la oración que la contiene. Cuando la oración aparece una sola vez en el fragmento, se intenta ampliarla al bloque lógico que la contiene, siempre que este no supere 1200 caracteres. Las coincidencias que producen el mismo texto dentro de una fuente se reúnen y conservan la mayor puntuación de detección. El resultado contiene el texto, el identificador de fragmento y la procedencia; en documentos incluye título, URL y páginas disponibles.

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

#pagebreak(weak: true)
=== Deduplicación y filtrado

La implementación actual reúne únicamente los enunciados cuyo texto es *idéntico*. Conserva un representante, la mayor puntuación de detección y las apariciones adicionales con su procedencia. No compara significados ni fusiona paráfrasis: dos formulaciones distintas de una misma condición pueden permanecer como evidencias separadas. Esta elección hace explícito el alcance de la deduplicación y evita interpretar automáticamente que dos textos similares imponen la misma obligación.

Con los valores predeterminados se descartan los grupos cuya puntuación de detección es inferior a 0,39. Después el cliente de decisión calcula la probabilidad de que cada representante aporte información útil sobre la propiedad. Se conserva cuando esa probabilidad alcanza 0,84. Ambos umbrales y el límite de contexto pueden configurarse. La extracción y el filtrado actúan sobre evidencias; no determinan por sí mismos si una entidad cumple una convocatoria.

Los experimentos históricos de agrupación semántica y de selección de fuentes del capítulo de resultados corresponden a versiones anteriores. Sus cifras describen esas ejecuciones y no deben atribuirse automáticamente a la implementación actual.


#ejemplo([Un requisito y dos menciones], [
Si el texto «La entidad debe disponer de un centro de actividad en Euskadi» aparece en la ficha y en un anexo, se conserva un solo representante con las dos procedencias. Si el anexo añade «en el que se instalará el equipo», la segunda redacción se mantiene separada. Esa precisión puede cambiar la evaluación del proyecto.
])

La elección de la unidad de texto también afecta al uso de la evidencia. Cuando un mismo párrafo describe dos requisitos, la aplicación recibe el bloque completo. Puede conservar así una excepción que depende de la frase anterior, aunque resulte más difícil identificar cuál de los requisitos sigue sin resolverse. En el capítulo de resultados se mide por separado la coincidencia literal con cada hecho y la cobertura de las oraciones dentro de los bloques.
