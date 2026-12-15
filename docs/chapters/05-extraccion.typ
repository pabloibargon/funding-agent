#import "../assets/figuras.typ": diagrama, ejemplo
= Extracción de campos y evidencias <campos>

Crawlstr incorpora al registro dos tipos de información (@extraccion).

- Los *atributos* recogen valores breves, como fechas e importes, y su posición en el resumen. Esta vía experimental permite distinguir las fechas de publicación, apertura y cierre. Sus resultados quedan fuera de la recomendación.
- Las *evidencias* conservan el pasaje que expresa una condición, sus excepciones y la fuente. Funding Agent las utiliza para evaluar el perfil.

#diagrama("extraccion", [Procesos de extracción de atributos y evidencias hasta su integración en el registro.]) <extraccion>

== Extracción de atributos <extraccion-atributos>

Cada portal puede describir sus convocatorias con campos distintos. El sistema descubre qué atributos se repiten en una muestra de resúmenes y utiliza ese esquema para extraer los valores del resto. La #link(<res-atributos>)[evaluación de atributos] compara este método con un esquema fijo.

#pagebreak(weak: true)
El caso de UKRI ilustra cómo Crawlstr descubre el esquema de atributos y lo aplica a una nueva convocatoria.

*1. Selección de la muestra.* Crawlstr elige al azar hasta veinte fichas distintas del portal. En los extractos de UKRI se aprecia que el importe puede corresponder al máximo por ayuda o al presupuesto total de la convocatoria.

#ejemplo([UKRI - extractos de la muestra de convocatorias], [
#table(columns: (1.3fr, 1fr, 1fr), inset: 3pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Convocatoria], [Importe indicado], [Closing date]),
  [Mission hubs], [Maximum award\ £15,000,000], [16 March 2027\ 4:00pm UK time],
  [Foundational technology hubs], [Maximum award\ £12,000,000], [16 March 2027\ 4:00pm UK time],
  [Bidirectional charging], [Total fund\ £15,000,000], [27 January 2027\ 11:00am UK time],
)
])

*2. Propuesta de campos.* El generador lee por separado los diez primeros resúmenes de la muestra, o todos si hay menos de diez. Para cada campo propone una etiqueta y aporta un valor que aparece en el texto. Crawlstr normaliza las etiquetas y cuenta en cuántas fichas se ha propuesto cada una.

#ejemplo([Ejemplo - propuesta de un campo con el formato de ADOPT], [
#text(fill: rgb("#15516a"))[Esta petición ilustra cómo se limita la respuesta a pares de etiqueta y valor.]

```json
{
  "prompt": "Extract structured information from this text.\nDiscover the field names yourself.\nOnly extract information supported by the text.\nIgnore interface elements and navigation labels.\nReturn only JSON in the following format:\n{\"fields\": [{\"key\": \"...\", \"value\": \"...\"}]}\n\nText:\n... Full ADOPT Grant: Round 11 ... Total fund: £5,000,000 ...",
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

#pagebreak(weak: true)
*3. Extracción en toda la muestra.* Cada lista distinta de etiquetas constituye un esquema provisional. GLiNER2.5 prueba cada esquema en todas las fichas de la muestra, incluso en aquellas en las que el generador omitió alguna etiqueta. Descarta las coincidencias con una puntuación inferior a 0,50. Crawlstr comprueba que las posiciones devueltas delimitan el valor extraído.

*4. Selección de campos.* Crawlstr favorece las etiquetas que el generador propone con frecuencia y para las que el extractor encuentra valores en buena parte de la muestra. La @criterios-esquema recoge también dos factores que penalizan la puntuación de cada etiqueta.

- Una *constancia alta* indica que el mismo valor se repite en casi todas las fichas. Aunque el campo sea fácil de extraer, aporta poca información para distinguir unas convocatorias de otras.
- Una *redundancia alta* indica que varias etiquetas señalan los mismos fragmentos de texto. Conservarlas todas supondría registrar varias veces el mismo dato y podría hacer que se interpretara como atributos distintos.

#figure(table(
  columns: (0.95fr, 2.45fr, 0.8fr),
  table.header([Indicador], [Definición], [Criterio]),
  [Descubrimiento $d$], [Proporción de resúmenes analizados por el generador en los que propone el campo.], [$d >= 0.20$],
  [Soporte $e$], [Proporción de fichas de desarrollo con al menos un valor.], [$e >= 0.75$],
  [Constancia $c$], [Frecuencia del valor más común entre las fichas con valor.], [$c < 0.85$],
  [Redundancia $r$], [Fracción de intervalos solapados con los de otra etiqueta.], [$r < 0.65$],
), caption: [Criterios de conservación de etiquetas en la configuración de Crawlstr.]) <criterios-esquema>

#ejemplo([UKRI - selección de la fecha de cierre], [
Supongamos que el generador propone _closing date_ en seis de los diez resúmenes que lee. El descubrimiento es $d = 6/10 = 0.60$. Si el extractor localiza la fecha en dieciocho de las veinte fichas, el soporte alcanza $e = 18/20 = 0.90$.

Si la fecha más frecuente aparece en nueve de esas dieciocho fichas, la constancia es $c = 9/18 = 0.50$. La fecha de cierre supera los primeros filtros y pasa a la comprobación de duplicados. En cambio, si todas las fichas muestran el estado «Open», su constancia alcanza el 100 % y Crawlstr descarta ese campo.
])

Para detectar duplicados, Crawlstr compara los intervalos que distintas etiquetas señalan en un mismo resumen. La *similitud de Jaccard* mide qué fracción de las posiciones que abarca la unión de dos intervalos $A$ y $B$ pertenece a ambos.

$ J(A,B) = abs(A inter B) / abs(A union B) $

Dos intervalos coinciden si $J(A,B) >= 0.80$. La *redundancia* $r$ de una etiqueta es la proporción de sus intervalos que coinciden con al menos un intervalo de otra etiqueta.

#ejemplo([UKRI - dos etiquetas para una misma fecha], [
La fecha «16 March 2027» ocupa 13 caracteres. Si _closing date_ y _deadline_ señalan la fecha completa, tanto la intersección como la unión abarcan esos 13 caracteres. Por tanto, $J = 13/13 = 1$.

Si coinciden en 12 de los 18 intervalos de _closing date_ y ninguna otra etiqueta coincide con los restantes, su redundancia es $r = 12/18 approx 0.67$. El valor supera el límite de 0,65.
])

Entre las etiquetas que alcanzan o superan ese límite, Crawlstr elimina la que obtiene la menor puntuación $q$ y vuelve a calcular la redundancia. Repite el proceso hasta que todas las etiquetas restantes cumplen el criterio.

$ q = d e (1-c) (1-r) $

*5. Validación del esquema.* Crawlstr reúne las etiquetas seleccionadas, repite la extracción con todas ellas a la vez y vuelve a aplicar los filtros. El esquema resultante se utiliza para procesar las demás convocatorias de la fuente.

#ejemplo([UKRI - esquema final y valores extraídos en Full ADOPT Grant: Round 11], [
Tras la validación, Crawlstr obtiene el siguiente #link(<res-atributos>)[esquema de atributos para UKRI].

```json
["closing date", "opening date", "publication date"]
```

Al aplicar el esquema a la ficha ADOPT, el extractor localizó los siguientes valores.

#table(columns: (1fr, 1.8fr, 0.7fr), inset: 3pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Atributo], [Valor en el resumen], [Intervalo]),
  [closing date], [3 February 2027 11:00am UK time], [$[503,534)$],
  [opening date], [3 December 2026 9:30am UK time], [$[458,488)$],
  [publication date], [4 December 2026], [$[428,443)$],
)
])

El registro almacena los distintos valores normalizados de cada campo junto con sus apariciones literales. Un intervalo $[a,b)$ incluye el carácter de posición $a$ y termina justo antes de $b$. La ausencia de valor queda representada mediante un nulo. Así se distingue una propiedad que forma parte del esquema pero falta en una ficha de otra propiedad que nunca se ha seleccionado para la fuente.

#pagebreak(weak: true)
#set par(leading: 0.53em, spacing: 0.73em)
== Extracción de evidencias por intervalos <intervalos>

¿Puede una empresa presentarse por su cuenta? Para responder, Funding Agent necesita la condición de participación y una referencia al documento donde aparece. Crawlstr busca esa condición en la ficha y en sus anexos. El siguiente ejemplo muestra cómo una expresión breve como «collaborations only» se convierte en una evidencia que permite #link(<perfil>)[evaluar el perfil].

#diagrama("evidencias", [Proceso de selección de fuentes y extracción de evidencias.])

*1. Dividir el texto.* Una convocatoria puede dedicar varias páginas al presupuesto antes de explicar quién puede participar. Para localizar directamente esa parte, Crawlstr divide cada sección de la ficha y cada documento en fragmentos que se puedan consultar por separado.

El programa agrupa párrafos y elementos de listas hasta reunir unos 1500 caracteres. Procura mantener la introducción de una lista junto a su primer elemento. Si un bloque supera los 2000 caracteres, busca un corte entre oraciones y, en último término, entre palabras. Los fragmentos son consecutivos y no se solapan.

#ejemplo([Un requisito entre dos páginas de un anexo], [
*Página 6* \ «This competition is open to»

*Página 7* \ «collaborations only.»

Crawlstr une las páginas del PDF antes de dividir el texto. Así puede conservar la oración completa en un fragmento y citar las páginas 6 y 7.
])

*2. Seleccionar los fragmentos por similitud semántica.* El modelo EmbeddingGemma convierte en vectores tanto los fragmentos como el nombre de la propiedad buscada. Así puede relacionar _Eligibility criteria_ con una frase que describe quién puede participar aunque emplee otras palabras.

La similitud del coseno entre el vector de la propiedad $u$ y el del fragmento $v$ es

$ s(u,v) = (u dot v) / (norm(u) norm(v)) $

Crawlstr selecciona hasta cuatro fragmentos HTML con la menor distancia coseno, calculada por pgvector como $1-s(u,v)$. A continuación consulta una sola vez cada anexo enlazado desde las secciones seleccionadas.

#set par(leading: 0.63em, spacing: 0.94em)
En la @seleccion-anexos, Crawlstr compara los fragmentos de las bases y la guía con _Eligibility criteria_. Selecciona hasta 27 entre ambos documentos, incluido el requisito de colaboración de las páginas 6 y 7.

#figure(
  block(width: 100%)[
    #set text(size: 9pt, fill: rgb("#173753"))
    #set par(justify: false, leading: 0.4em)
    #let teal = rgb("#006b72")
    #let muted = rgb("#516478")
    #let card(body, selected: true) = block(
      width: 100%, height: 100%, inset: 6pt, radius: 4pt,
      fill: if selected { rgb("#e3f5f2") } else { rgb("#f0f3f6") },
      stroke: if selected { 0.8pt + teal } else { 0.5pt + rgb("#ced7e1") },
      text(fill: if selected { teal } else { muted }, body),
    )
    #let stage(body) = block(width: 100%, inset: 5pt, radius: 3pt,
      fill: rgb("#173753"), text(fill: white, weight: "bold", body))
    #let down = align(center, text(fill: teal, size: 14pt)[↓])
    #stage[1. Similitud con «Eligibility criteria» en la ficha HTML]
    #grid(columns: (1fr, 1fr, 1fr), column-gutter: 6pt, rows: (55pt, 16pt, 23pt),
      card([*Who can apply* #linebreak() Similitud 0,91 #linebreak() «Check the rules for partnerships.»]),
      card([*How to apply* #linebreak() Similitud 0,78 #linebreak() «Check who can lead the project.»]),
      card([*Key dates* #linebreak() Similitud 0,24 #linebreak() «Applications close in February.»], selected: false),
      down, down, [],
      card([*Bases de la convocatoria*]),
      card([*Guía de solicitud*]),
      card([Calendario excluido], selected: false),
    )
    #stage[2. Similitud con «Eligibility criteria» en los documentos enlazados]
    #grid(columns: (1fr, 1fr), gutter: 5pt, rows: (47pt, 43pt),
      card([*Bases, pp. 6-7* #linebreak() Similitud 0,94 #linebreak() «This competition is open to collaborations only.»]),
      card([*Guía, p. 3* #linebreak() Similitud 0,86 #linebreak() «The lead applicant must be a UK business.»]),
      card([*Bases, p. 12* #linebreak() Similitud 0,32 #linebreak() «Payments are made quarterly.»], selected: false),
      card([*Guía, p. 8* #linebreak() Similitud 0,18 #linebreak() «Upload the form as a PDF.»], selected: false),
    )
  ],
  kind: image,
  caption: [Los dos fragmentos más afines por etapa, con puntuaciones ilustrativas.],
) <seleccion-anexos>

*3. Localizar las palabras que expresan el requisito.* El modelo recibe cada fragmento seleccionado y el nombre de la propiedad. Devuelve el texto que considera pertinente, sus posiciones dentro del fragmento y una puntuación de detección.

#ejemplo([Localización de la condición de participación], [
En esta petición simplificada, el fragmento contiene una sola oración.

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
  {"text": "collaborations only",
   "span": [28, 47], "found": 0.9}
]}}}
```

El intervalo $[28,47)$ empieza en la «c» de «collaborations» y termina justo antes del punto final. El modelo asigna a la detección una puntuación de 0,90.
])

*4. Recuperar el contexto.* Crawlstr comprueba que las posiciones devueltas delimitan exactamente el texto indicado y recupera la oración que lo contiene. Si la oración aparece una sola vez en el fragmento, amplía el pasaje al bloque completo siempre que este ocupe como máximo 1200 caracteres. Así puede conservar una excepción o una aclaración en la frase siguiente.

#ejemplo([Del intervalo a la oración completa], [
*Intervalo detectado* \ «collaborations only»

*Oración recuperada* \ «This competition is open to collaborations only.»

La oración identifica a qué se aplica la restricción. Para consultar el original, Crawlstr conserva el identificador del fragmento, el título, la dirección del documento y las páginas disponibles.
])

Si el servicio de decisión solo admite la evaluación de oraciones completas, Crawlstr las presenta en grupos de hasta ocho y conserva las que superan una puntuación de 0,30. A partir de ahí aplica los mismos criterios de contexto y filtrado.

*5. Filtrar las evidencias.* Cuando la ficha y un anexo reproducen el mismo texto, Crawlstr conserva una copia, la puntuación de detección más alta y todas las procedencias. Mantiene separadas las formulaciones distintas porque una sola palabra puede cambiar el alcance de la condición.

Una vez agrupadas las menciones idénticas, Crawlstr comprueba la puntuación de detección. Si alcanza 0,39, el modelo de decisión recibe el pasaje completo y su procedencia para valorar si aporta información sobre la propiedad buscada. Crawlstr conserva la evidencia cuando esta segunda puntuación alcanza 0,84.

#ejemplo([Resultado para la consulta sobre participación individual], [
La detección de «collaborations only» obtiene 0,90 y supera el primer filtro. Supongamos que el modelo asigna una relevancia de 0,95 a la oración «This competition is open to collaborations only.» para la propiedad _Eligibility criteria_. El registro incorpora entonces la condición junto con la referencia a las páginas 6 y 7 del anexo.

Al evaluar a una empresa que se presenta sola, Funding Agent puede señalar la incompatibilidad y mostrar la frase que la justifica.
])

La #link(<res-evidencias>)[evaluación de evidencias] mide cuántas condiciones se recuperan y qué oraciones quedan cubiertas. La #link(<agrupacion>)[comparación de estrategias de agrupación] analiza el efecto de reunir también pasajes con significado similar.
