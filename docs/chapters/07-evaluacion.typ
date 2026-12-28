#set table(inset: (x: 4pt, y: 4pt))
#show figure: set block(above: 1em, below: 1em)
#set par(leading: 0.52em, spacing: 0.71em)
#import "../assets/figuras.typ": ejemplo
#import "../assets/graficos.typ": comparacion
= Evaluación y resultados <evaluacion>

Si una convocatoria queda fuera de la recomendación, ¿cómo saber si falló la búsqueda o se interpretó mal un requisito? Cada prueba parte de una entrada conocida para poder atribuir el error a una etapa concreta. Al evaluar la elegibilidad, por ejemplo, se entrega al modelo el requisito correcto para que los errores de extracción queden fuera del análisis.

== Objetivos y criterios de éxito <criterios-oe>

Los umbrales de los cinco objetivos de la #link(<inicio>)[introducción] reflejan las consecuencias de cada error. Si el agente omite una ficha, ninguna etapa posterior podrá recuperarla, mientras que un requisito pendiente todavía se puede aclarar durante la consulta.

*OE1. Descubrir listados en directo.* El agente debe recuperar todas las fichas visibles de los tres listados de referencia en el orden en que aparecen y sin añadir otras.

*OE2. Conservar la procedencia.* Desde cualquier fragmento debe ser posible volver a la ficha de origen y localizar el texto en la sección o el anexo correspondiente.

*OE3. Extraer campos y condiciones.* Se exige una F1 mínima del 70 % para los campos fijos y conservar al menos el 75 % de las oraciones pertinentes. Dentro de cada caso se cuentan las repeticiones literales, que en conjunto pueden representar como máximo el 10 % de las apariciones de oraciones anotadas.

*OE4. Priorizar y aclarar.* Se exige al menos un 80 % de aciertos en la primera posición de la lista y un 70 % en la valoración de elegibilidad. Cuando queda un requisito pendiente, la primera pregunta debe referirse a él en al menos el 90 % de las ocasiones.

*OE5. Responder con citas.* Todas las citas deben reproducir el texto de la fuente y remitir a la dirección correcta. Se exige además acertar en al menos el 80 % de las preguntas con respuesta y abstenerse en al menos el 80 % de las que carecen de respaldo.

El #link(<conclusiones>)[balance final] distingue entre objetivos alcanzados, cuando se cumplen todos sus criterios, parcialmente alcanzados, cuando se cumplen solo algunos, y no alcanzados, cuando no se cumple ninguno.

El banco inicial permite examinar los errores de cada etapa con los #link(<modelos>)[modelos locales]. Sus anotaciones se revisaron antes de la evaluación y los ejemplos se pueden localizar por título en los archivos del #link(<anexo>)[anexo]. Para valorar la extracción, la ordenación, la elegibilidad y la consulta se utilizan los resultados de la #link(<panel>)[comparación entre seis portales]. En esa prueba, cada portal aporta el mismo número de ejemplos por tarea.

#pagebreak(weak: true)
== Navegación y procedencia documental <res-nav>

Para establecer la referencia, se abrió cada listado en una sesión nueva de Chromium y, tras resolver el consentimiento, se recogieron las direcciones visibles mediante selectores propios de cada portal. Sin disponer de esos selectores ni de recorridos guardados, el agente recuperó las 120 fichas en el orden original, 10 en UKRI, 100 en la BDNS y 10 en Research Ireland.

En la copia del catálogo se comprobó que cada fragmento tuviera una ficha con dirección y una posición única dentro de su sección o anexo. En los anexos se verificó además la dirección del documento y, en los PDF, el intervalo de páginas. En todos los casos fue posible localizar el texto original.

== Clasificación de convocatorias

El clasificador recibió la definición de convocatoria y 36 textos de la BDNS, UKRI y Wellcome. La mitad eran convocatorias individuales y el resto, textos como encabezados, directorios o noticias que podían confundirse con ellas.

#ejemplo([Ejemplo de clasificación de una ficha y su encabezado], [
*Convocatoria.* «Full ADOPT Grant: Round 11» seguido del resumen que describe quién puede solicitar la ayuda y qué actividades financia. La salida esperada es `accept = true`.

*Encabezado.* Como «Funding opportunity» puede aparecer en muchas fichas sin identificar una convocatoria concreta, se espera `accept = false`.
])

La *exactitud* mide qué proporción de las decisiones coincide con la anotación. Al aceptar un texto, el clasificador suma un verdadero positivo (VP) si es una convocatoria y un falso positivo (FP) si pertenece a otra categoría. Cada convocatoria que rechaza cuenta como falso negativo (FN).

La *precisión* indica qué proporción de los textos aceptados eran convocatorias, mientras que la *exhaustividad* mide qué proporción de las convocatorias anotadas llegó al catálogo. Su media armónica es la *medida $F_1$*.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Fuente], [VP], [FP], [FN], [Precisión], [Exhaustividad], [F1]),
  [BDNS], [6], [5], [0], [54,5 %], [100,0 %], [70,6 %],
  [UKRI], [9], [0], [0], [100,0 %], [100,0 %], [100,0 %],
  [Wellcome], [2], [0], [1], [100,0 %], [66,7 %], [80,0 %],
  [*Total*], [17], [5], [1], [77,3 %], [94,4 %], [85,0 %],
), caption: [Clasificación individual de 36 textos. Cada fuente aporta tantos positivos como negativos.])

El clasificador acertó en *30 de 36 casos*. Entre los cinco textos que aceptó por error había ayudas con un beneficiario ya designado, sin vía de solicitud para el lector. El único rechazo incorrecto fue el de una convocatoria ya cerrada, pues la anotación distingue el tipo de publicación de su vigencia.

#pagebreak(weak: true)
== Extracción de atributos <res-atributos>

La elección de los campos que debe localizar el extractor puede dejarse en manos de quien configura el sistema o del propio sistema. En el primer caso se fijan de antemano cinco campos (título, beneficiarios, presupuesto, intensidad y plazo), mientras que en el segundo el sistema #link(<extraccion-atributos>)[propone los campos] tras leer nueve resúmenes.

Para que la comparación sea equitativa, ambas variantes se aplican después a los mismos 21 resúmenes, distintos de los que sirvieron para proponer los campos.

Cada valor se identifica por el nombre del campo y por el intervalo que ocupa en el resumen original, contando los caracteres Unicode desde cero y excluyendo la posición final. El evaluador admite varios nombres para un mismo campo. Por ejemplo, «fecha límite» y _application deadline_ se comparan con el campo de referencia _deadline_.

#ejemplo([Ejemplo de anotación de atributos], [
*Entrada.* Resumen de «Full ADOPT Grant: Round 11».

*Salida esperada.* Cada fila identifica el campo y el intervalo que ocupa su valor en el texto.

#table(columns: (1fr, 1fr, 2.4fr), inset: 4pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Campo], [Intervalo], [Texto esperado]),
  [title], [$[0,26)$], [Full ADOPT Grant: Round 11],
  [applicants], [$[27,83)$], [Farming, growing or forestry businesses based in England],
  [budget], [$[399,409)$], [£5,000,000],
  [deadline], [$[503,534)$], [3 February 2027 11:00am UK time],
)
])

Para que un valor cuente como acierto deben coincidir el campo y los dos extremos del intervalo, y cada valor anotado cuenta una sola vez aunque se devuelva por duplicado. En el ejemplo, extraer «3 February 2027» sin la hora ni la zona horaria produciría un falso positivo por el intervalo incompleto y un falso negativo por el plazo completo que quedó sin recuperar.

Cada resumen puede aportar varios valores. Los aciertos, los valores sobrantes y los omitidos se suman en los 21 resúmenes antes de calcular la precisión y la exhaustividad. La *coincidencia exacta por ficha* exige además recuperar todos los valores sin añadir ninguno, lo que incluye devolver una lista vacía si la referencia está vacía.

#pagebreak(weak: true)
*Campos predefinidos.* Con las cinco etiquetas fijas, el extractor localizó los ocho presupuestos anotados, pero ninguna de las nueve fechas de cierre coincidió por completo con la referencia. En los 21 resúmenes recuperó 18 de los 50 valores anotados y añadió 66 intervalos incorrectos. La precisión fue del 21,4 % y la exhaustividad del 36,0 %.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Campo], [Anotados], [Aciertos], [Sobrantes (FP)], [Omitidos (FN)], [F1]),
  [Título], [21], [5], [5], [16], [32,3 %],
  [Solicitantes], [12], [5], [16], [7], [30,3 %],
  [Presupuesto], [8], [8], [4], [0], [80,0 %],
  [Plazo], [9], [0], [30], [9], [0,0 %],
  [Intensidad], [0], [0], [11], [0], [—],
  [*Total*], [50], [18], [66], [32], [26,9 %],
), caption: [Intervalos exactos con etiquetas fijas. Los 21 resúmenes carecían de porcentajes de financiación explícitos, por lo que las 11 extracciones de intensidad cuentan como falsos positivos.])

Los cuatro importes que el extractor añadió como presupuestos correspondían a otros conceptos. En los plazos, en cambio, a veces solo recuperó parte del dato, como el día de cierre sin la hora.

*Descubrimiento de etiquetas.* El sistema propuso 12 campos a partir de 9 resúmenes y extrajo 78 valores en los otros 21. Recuperó 3 de los 50 valores anotados, todos plazos de cierre, con una F1 del 4,7 %. Entre los campos propuestos fuera de la referencia, _opening date_ recuperó la fecha y hora de apertura de «Full ADOPT Grant: Round 11» (3 de diciembre de 2026 a las 9:30, hora del Reino Unido), y _funding duration_ recuperó la duración de «Wellcome Early-Career Awards» (5 años).

*La extracción de atributos es experimental.* Sus aciertos y errores afectan únicamente a las métricas de esta prueba. El flujo de recomendación utiliza los resúmenes para buscar convocatorias y los #link(<intervalos>)[pasajes de las bases] para valorar la elegibilidad. La consulta recupera sus propias citas de la documentación.

#pagebreak(weak: true)
== Extracción de evidencias <res-evidencias>

La prueba empieza cuando el buscador ya ha localizado el pasaje. Se entregan al extractor 24 pasajes de referencia, de los que ocho carecen de requisitos, para comprobar qué condiciones detecta y cuáles llegan al usuario.

El extractor marca el texto que parece expresar una condición de participación y lo amplía para conservar el contexto. Por ejemplo, si detecta «collaborations only», devuelve la frase que aclara que toda la convocatoria se limita a proyectos en colaboración. El sistema reúne las copias idénticas y descarta los bloques cuya detección tiene una puntuación baja. Después, un modelo de decisión lee cada bloque restante y valora si aporta información útil sobre quién puede participar. Solo se guardan como evidencias los bloques que superan ese control de relevancia.

#ejemplo([Dos requisitos anotados en el mismo pasaje], [
*Participación.* La convocatoria solo admite proyectos en colaboración.

*Liderazgo.* Para liderar un proyecto, la organización debe ejercer una actividad agrícola, hortícola o forestal en Inglaterra, acreditar que ya está establecida y colaborar con al menos otra empresa agraria del Reino Unido.
])

La anotación agrupa las condiciones de liderazgo en un único requisito. En el conjunto de la prueba, las 25 oraciones pertinentes expresan 24 requisitos distintos porque uno aparece formulado de dos maneras.

*Información que conserva la extracción.* Los bloques guardados contenían completas las 25 oraciones pertinentes y solo 3 de las 12 ajenas a los requisitos. Con los pasajes de referencia ya localizados, el lector podía consultar todas las condiciones anotadas leyendo 28 oraciones en vez de las 37 de los pasajes completos.

*Coincidencia exacta con la anotación.* Solo 5 de las 25 oraciones se devolvieron como bloques independientes con los mismos límites de la referencia. Si el sistema devuelve juntas las condiciones de participación y liderazgo, ambas siguen disponibles para el lector, pero el recuento estricto pierde las dos coincidencias porque espera un bloque por separado. Con ese criterio se recuperaron 5 de los 24 requisitos, tanto antes de seleccionar las evidencias como después. En ambas etapas hubo 11 bloques sin coincidencia exacta.

#comparacion((
  ([Precisión], 67.6, 89.3),
  ([Exhaustividad], 100, 100),
  ([F1], 80.6, 94.3),
), ([Pasaje completo], [Bloques guardados]), [Cobertura por oración en porcentaje.])

Las tres oraciones adicionales describían el objetivo científico de la ayuda y aparecían junto a una condición sobre la entidad solicitante.

#pagebreak(weak: true)
== Recuperación bilingüe

Para estudiar qué ocurre cuando el solicitante y el portal utilizan lenguas distintas, se busca cada convocatoria dos veces, una en castellano y otra en inglés. De los 24 resúmenes, 12 proceden de la BDNS, 9 de UKRI y 3 de Wellcome.

Los resúmenes se mantienen en su lengua original y se ordenan con dos métodos. Mientras que EmbeddingGemma compara los vectores de la consulta y del resumen, BM25 se basa en las palabras que ambos comparten y da más peso a las que aparecen en pocas fichas.

#ejemplo([La misma convocatoria en primer lugar en castellano e inglés], [
```json
{
  "queries": {
    "en": "Grants for English farmers to demonstrate agricultural innovations",
    "es": "Ayudas a agricultores ingleses para ensayar innovaciones"
  }
}
```

EmbeddingGemma situó «Full ADOPT Grant: Round 11» en primer lugar con ambas consultas.
])

La posición que ocupa la convocatoria de referencia en cada búsqueda permite valorar tanto la probabilidad de encontrarla entre los primeros resultados como el esfuerzo que supone llegar hasta ella.

- El *acierto entre los primeros $k$ resultados* (_Recall_\@k) indica en qué proporción de las consultas aparece la convocatoria buscada al revisar los primeros $k$ puestos. Con una única referencia por consulta, basta con comprobar si está dentro de ese grupo.
- El *rango recíproco medio* (MRR) permite distinguir posiciones dentro del grupo. Cada consulta aporta el inverso de la posición de su referencia y se promedian esas aportaciones. Cuanto más cerca de uno esté el resultado, antes encontrará el usuario la convocatoria.

Si la convocatoria de referencia aparece en segundo lugar en castellano y en cuarto en inglés, solo la primera consulta cuenta como acierto entre los tres primeros resultados. Para el MRR, ambas aportan información sobre la posición obtenida, con valores de 0,50 y 0,25 respectivamente.

*Variabilidad de la comparación.* Para estimar cuánto depende la diferencia entre los métodos de las fichas elegidas, se forman nuevas muestras mediante sorteos con reemplazo dentro de cada fuente. Cada ficha conserva juntas sus dos consultas y las posiciones obtenidas con ambos métodos. La distribución de las diferencias de aciertos en primer lugar permite estimar un intervalo de confianza del 95 % mediante percentiles.

#pagebreak(weak: true)
La búsqueda vectorial situó la convocatoria correcta en primer lugar en las 48 consultas. Con BM25, el resultado dependió del idioma. Acertó en 23 de 24 búsquedas cuando la consulta y la ficha compartían lengua y en 11 de 24 cuando eran distintas.

#comparacion((
  ([Mismo idioma], 95.8, 100),
  ([Idiomas distintos], 45.8, 100),
  ([Conjunto], 70.8, 100),
), ([BM25], [EmbeddingGemma]), [Porcentaje de consultas con el registro de referencia en primera posición.])

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Método y consulta], [Casos], [Primera], [Tres primeras], [MRR]),
  [BM25, mismo idioma], [24], [23], [24], [0,979],
  [BM25, otro idioma], [24], [11], [12], [0,516],
  [BM25, total], [48], [34], [36], [0,748],
  [Vectorial, mismo idioma], [24], [24], [24], [1,000],
  [Vectorial, otro idioma], [24], [24], [24], [1,000],
  [Vectorial, total], [48], [48], [48], [1,000],
), caption: [Aciertos acumulados y rango recíproco medio en las mismas 48 consultas.])

El caso extremo se dio en nueve búsquedas en las que la consulta y el resumen carecían de palabras en común. Incluso en esas condiciones, el método vectorial situó las nueve referencias en primer lugar.

Cuando la consulta y la ficha estaban en lenguas distintas, la ventaja del método vectorial en primera posición fue de *54,2 puntos porcentuales*, con un intervalo de confianza del 95 % de 50,0 a 62,5 puntos estimado por remuestreo. En las búsquedas en una misma lengua, el intervalo iba de 0,0 a 12,5 puntos.

La #link(<eval-multi>)[prueba con 494 candidatas] permite comprobar si esta ventaja se mantiene al ampliar el catálogo.

#pagebreak(weak: true)
== Recuperación multilingüe <eval-multi>

Para distinguir el efecto de ampliar el catálogo del que tiene cambiar la lengua de consulta, primero se repiten las 48 búsquedas bilingües entre 494 resúmenes. A continuación se añaden otras 48 consultas sobre 12 fichas de 2 portales autonómicos.

#figure(table(
 columns: (1fr, 1fr, 1fr),
 table.header([Fuente], [Lengua de la ficha], [Consultas]),
 [ACCIÓ @accio], [Catalán], [6 fichas × 4 lenguas],
 [SPRI @spri], [Euskera], [6 fichas × 4 lenguas],
), caption: [Ampliación del banco con consultas en catalán, euskera, castellano e inglés.])

#ejemplo([Una ficha en euskera entre las tres primeras con cuatro lenguas de consulta], [
- *Catalán.* Substituir maquinària antiga per equips industrials avançats
- *Euskera.* Makineria zaharra ordeztu industria ekipamendu aurreratuarekin
- *Castellano.* Sustituir maquinaria antigua por equipos industriales avanzados
- *Inglés.* Replace old machinery with advanced industrial equipment

Entre 494 candidatas, EmbeddingGemma situó «Renove Smart Industry 2026» en primer lugar con las consultas en euskera, castellano e inglés y en tercer lugar con la consulta en catalán.
])

Se comparan los aciertos en primera posición y entre las tres primeras, junto con el MRR de ambas ordenaciones.

Al ampliar el catálogo de 24 a 494 candidatas, la búsqueda vectorial perdió el primer puesto en cinco de las 48 consultas originales. Aun así, situó la referencia en cabeza en 43 búsquedas frente a las 29 de BM25.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Objetivos], [Método], [Primera], [Tres primeras], [MRR]),
  [Banco original], [BM25], [29/48], [34/48], [0,669],
  [Banco original], [Vectorial], [43/48], [45/48], [0,922],
  [ACCIÓ y SPRI], [BM25], [10/48], [13/48], [0,268],
  [ACCIÓ y SPRI], [Vectorial], [30/48], [39/48], [0,740],
  [*Conjunto*], [BM25], [39/96], [47/96], [0,468],
  [*Conjunto*], [Vectorial], [73/96], [84/96], [0,831],
), caption: [Recuperación sobre 494 resúmenes con un único objetivo por consulta.])

Para las 12 nuevas fichas se puede comparar la misma intención de búsqueda en cuatro lenguas. El método vectorial coloca la referencia entre las tres primeras en 10 de las 12 consultas en catalán, euskera y castellano, y en 9 de las 12 en inglés. La diferencia entre lenguas es mayor si solo se acepta el primer resultado.

#comparacion((
  ([Catalán], 33.3, 41.7),
  ([Euskera], 33.3, 66.7),
  ([Castellano], 16.7, 75),
  ([Inglés], 0, 66.7),
), ([BM25], [EmbeddingGemma]), [Aciertos en primera posición por lengua de consulta, en porcentaje. Cada fila reúne las mismas 12 fichas de los dos portales.])

Como cada lengua se evaluó con las mismas 12 convocatorias, basta con que una pase del primer al segundo puesto para que la tasa de aciertos en primera posición varíe 8,3 puntos. Al ampliar la comparación a los tres primeros resultados se aprecia mejor cuándo el usuario sigue teniendo la referencia a la vista.

== Localización de requisitos en la ficha <res-localizacion>

Encontrar la convocatoria es solo el primer paso, porque el extractor necesita recibir el pasaje que contiene el requisito. En cada una de las 12 fichas autonómicas se marcó ese fragmento HTML y se comparó la búsqueda en inglés con una consulta en la lengua del portal.

#ejemplo([La consulta en catalán localiza el pasaje sobre beneficiarios], [
En «Ajuts d’exploració tecnològica», la consulta en catalán situó en primer lugar el pasaje que identifica a los beneficiarios. Con la consulta en inglés había quedado en quinta posición, fuera de los cuatro fragmentos que recibe el extractor.
])

Se cuenta en cuántas fichas aparece el requisito entre los cuatro primeros fragmentos, que son los que recibe el extractor. El MRR aporta información también cuando el pasaje queda fuera de esa selección. Por ejemplo, si pasa del décimo al quinto puesto al cambiar la lengua, mejora el MRR, aunque el extractor siga sin recibirlo.

Aunque ambos portales aportaron seis fichas, el número de fragmentos entre los que había que buscar cada requisito variaba según la fuente.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Fuente], [Secciones], [Frag. HTML], [Archivos PDF], [Frag. PDF]),
  [ACCIÓ], [58], [57], [7], [112],
  [SPRI], [129], [114], [0], [0],
  [*Total*], [187], [171], [7], [112],
), caption: [Contenido incorporado a PostgreSQL. Se comprobó la presencia de vectores de 768 dimensiones en los resúmenes y fragmentos.])

Con la consulta en inglés llegaron al extractor 3 de los 12 pasajes de referencia, frente a 4 cuando se buscó en la lengua del portal. En ambos casos, todos los pasajes recuperados procedían de ACCIÓ.

#figure(table(
  columns: (1fr, auto, auto, auto),
  align: (left, left, right, right),
  table.header([Fuente], [Consulta], [Entre los cuatro primeros], [MRR]),
  [ACCIÓ], [Inglés], [3/6], [0,424],
  [ACCIÓ], [Catalán], [4/6], [0,431],
  [SPRI], [Inglés], [0/6], [0,078],
  [SPRI], [Euskera], [0/6], [0,070],
), caption: [Localización de un pasaje de referencia por ficha con la etiqueta inglesa o una consulta sobre requisitos y beneficiarios en la lengua del portal.])

Al formular la consulta en catalán se recuperaron dos pasajes adicionales y se perdió uno que se había localizado en inglés. En las fichas en euskera, los seis pasajes quedaron fuera de los cuatro primeros puestos con ambas consultas.

Una posible explicación está en la extensión de las fichas en euskera, que reunían el doble de fragmentos HTML. Al limitar la selección a cuatro por ficha, el extractor recibía una proporción menor del texto.

El filtro conservó 26 evidencias en tres fichas. En las otras nueve, el sistema carecía de evidencias para evaluar el perfil.

En estos casos, la aplicación conserva la convocatoria en los resultados, indica que la elegibilidad es #link(<orden>)[incierta] y ofrece el enlace a la ficha oficial. El solicitante puede revisar las bases aunque la extracción haya fallado.

#pagebreak(weak: true)
== Selección de documentos <res-fuentes>

A partir de tres trazas históricas del portal europeo se estudia si los enlaces de las secciones más relevantes ayudan a localizar documentos específicos de cada convocatoria.

Para buscar «Eligibility criteria», ambas estrategias parten de los mismos fragmentos HTML y reservan el mismo espacio para los anexos. Lo que cambia es el conjunto de documentos entre los que se elige.

- *Global.* Se consideran todos los documentos de la ficha.
- *Jerárquica.* Solo se consideran los documentos enlazados desde las secciones de los cuatro fragmentos HTML seleccionados.

#ejemplo([Ejemplo de selección de anexos en una convocatoria europea], [
*Entrada.* La traza contiene 2650 unidades entre el resumen, la ficha y los anexos. Las secciones seleccionadas remiten a un único documento.

*Comprobación.* En la variante jerárquica, todos los fragmentos documentales deben proceder de ese archivo. En la global pueden proceder de cualquier anexo de la ficha.
])

*Búsqueda global.* En la primera ficha, los 27 pasajes recuperados procedían de documentos compartidos con otras convocatorias. Para comprobar si las bases generales desplazaban a los anexos específicos, se redujo la puntuación de los documentos según el número de fichas que los compartían.

La frecuencia media de las fuentes seleccionadas bajó de 39,89 a 35,04 fichas, pero solo cambiaron cinco de los 27 fragmentos y todos seguían procediendo de documentos compartidos.

*Búsqueda jerárquica.* Al limitar la búsqueda a los enlaces de las secciones elegidas, quedó un solo documento por ficha, con la particularidad de que dos de las tres fichas remitían al mismo anexo.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Registro], [HTML], [Anexos], [Frag. de anexos], [Vinculados], [Comunes]),
  [5], [23], [13], [2824], [119], [5],
  [117], [28], [14], [2621], [110], [4],
  [118], [25], [16], [2918], [110], [4],
), caption: [Fragmentos disponibles, vinculados a las secciones elegidas y comunes a ambas selecciones de 27 pasajes documentales.])

De los 93 fragmentos que seleccionó cada estrategia, coincidían los 12 fragmentos HTML de partida y solo 13 de los 81 procedentes de anexos. Entre ambas estrategias se procesaron así 161 entradas distintas.

#pagebreak(weak: true)
*Coincidencia entre convocatorias.* Para saber si las estrategias recuperaban textos distintos para cada convocatoria, se compararon las tres fichas por parejas antes de la extracción y después de agrupar y filtrar los enunciados. El *índice de Jaccard* mide qué proporción de los pasajes distintos de cada pareja aparece literalmente en ambas fichas. Vale cero si no comparten ninguno y uno si las listas contienen los mismos textos.

#figure(table(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: (left, left, right, right),
  table.header([Registros], [Selección], [J de entradas], [J de salidas]),
  [5 y 117], [Global], [0,590], [0,780],
  [5 y 117], [Jerárquica], [0,000], [0,026],
  [5 y 118], [Global], [0,590], [0,780],
  [5 y 118], [Jerárquica], [0,000], [0,026],
  [117 y 118], [Global], [1,000], [1,000],
  [117 y 118], [Jerárquica], [1,000], [1,000],
), caption: [Índice de Jaccard de textos completos antes de extraer y tras el filtrado con agrupación.])

Cuando las fichas remitían a anexos distintos, seguir los enlaces de las secciones permitió recuperar información más específica de cada convocatoria. De los 41 textos distintos que produjo la selección global, 32 aparecían en ambas fichas, mientras que con la selección jerárquica solo se repitieron tres de 116.

En las dos fichas que remitían al mismo anexo, ambas estrategias devolvieron listas idénticas para las dos convocatorias. Al buscar la misma propiedad en el mismo documento, el sistema volvió a seleccionar los mismos párrafos.

#ejemplo([El anexo aporta una condición que se puede contrastar con el perfil], [
Al seguir el enlace de la sección pertinente, el sistema llegó a la página 9 del anexo, que enumera los países en los que puede estar establecida la entidad. La lista permite comprobar si el lugar de establecimiento del solicitante cumple el requisito.
])

En ese ejemplo, la búsqueda global había devuelto un pasaje de la página 41 del manual general que remitía a las bases. En una revisión exploratoria anterior, la selección global produjo cinco enunciados, de los que uno era secundario y cuatro irrelevantes. Con la selección jerárquica aparecieron dos que ayudaban a valorar la candidatura, aunque para encontrarlos había que leer también siete enunciados secundarios y seis irrelevantes.

#pagebreak(weak: true)
== Coste de la agrupación <agrupacion>

Agrupar enunciados de significado próximo puede ahorrar tiempo de lectura a costa de exigir más trabajo al modelo. Para medir ese efecto en las tres convocatorias del portal europeo se aplica el filtro de relevancia dos veces a cada selección, primero a los enunciados por separado y después a un representante de cada grupo.

#ejemplo([Comparación sobre una misma selección documental], [
Ambas variantes reciben los mismos cuatro fragmentos HTML y 27 fragmentos de anexos. Se compara cuántos enunciados llegan al usuario en cada variante.
])

Se mide cuánto se reduce la lista que debe leer el usuario y cuántas decisiones adicionales exige esa reducción. Se cuentan por separado las peticiones al servicio porque varias decisiones pueden aprovechar una respuesta previa.

Al repetir el recuento con filtros cada vez más exigentes se distingue el efecto de agrupar textos del de descartar los menos relevantes.

Agrupar los enunciados antes de filtrarlos redujo en menos del 6 % el número de textos que recibe el lector y más que duplicó las decisiones del modelo. El coste adicional procede de comparar pares de enunciados para decidir cuáles se pueden fusionar.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Selección], [Entrada], [Pares], [Fusiones], [Relevancia], [Salida]),
  [Global sin agrupar], [129], [0], [0], [129], [119],
  [Global agrupada], [129], [138], [7], [122], [112],
  [Jerárquica sin agrupar], [200], [0], [0], [200], [190],
  [Jerárquica agrupada], [200], [259], [9], [191], [181],
), caption: [Recuento acumulado de enunciados y decisiones lógicas en los tres registros de la validación ampliada.])

En la selección global, agrupar los enunciados redujo en siete los textos finales y elevó de 129 a 260 las decisiones del modelo. En la jerárquica, el lector recibió nueve textos menos a cambio de pasar de 200 a 450 decisiones.

Las cuatro variantes reutilizaron resultados intermedios. En conjunto se enviaron 451 peticiones al servicio de decisión y ocho al de representación vectorial.

También se estimó cuánto se ahorraría al omitir las comparaciones entre enunciados de un mismo fragmento. En una muestra de 38 enunciados, el coste sin caché habría bajado de 60 a 38 decisiones, con un único cambio en las tres fichas examinadas. Dos enunciados que antes se agrupaban quedaron separados.

*Efecto del filtro.* Al elevar la relevancia mínima de 0,50 a 0,80, la selección global pasó de 95 textos a 58 y la jerárquica de 154 a 112. Para valorar el efecto sobre el solicitante también importa qué requisitos se pierden al acortar la lista.

#pagebreak(weak: true)
== Elegibilidad por condición <res-eleg>

Cada uno de los 12 resúmenes británicos aporta 4 casos. Se contrasta un mismo requisito con tres perfiles, uno que lo cumple, otro que lo incumple y un tercero con datos insuficientes. Como control se añade un dato administrativo que no impone obligaciones al solicitante.

#ejemplo([Ejemplo de evaluación de la elegibilidad], [
*Condición.* «Farming, growing or forestry businesses based in England can apply for a share of up to £5 million for on-farm trial and demonstration projects, to improve adoption of new ideas or solutions in the agricultural sector.»

#table(columns: (2.4fr, 1fr), inset: 4pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Perfil de la empresa agrícola], [Salida esperada]),
  [Inglaterra, ensayo en la explotación], [Cumplida],
  [Inglaterra, proyecto sin especificar], [Indeterminada],
  [Escocia, ensayo en la explotación], [Incumplida],
)
])

En la *matriz de confusión*, las filas indican la decisión esperada y las columnas la del sistema. La proporción de casos en la diagonal mide la exactitud. Fuera de ella se distingue si el modelo invirtió la decisión, dejó pendiente un caso resoluble o decidió sin datos suficientes.

Se compara la clase más probable con la decisión de la aplicación, que deja pendiente la condición si la puntuación máxima queda por debajo de 0,70.

En el banco inicial, *el sistema nunca confundió «cumple» con «incumple»*, aunque dejó pendientes 11 de los 24 casos en los que había datos suficientes para decidir. Entre los 13 que resolvió correctamente, detectó 8 de las 12 incompatibilidades y confirmó 5 de los 12 cumplimientos.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Referencia], [Cumple], [Incumple], [Indeterminada], [No aplicable]),
  [Cumple], [*5*], [0], [7], [0],
  [Incumple], [0], [*8*], [4], [0],
  [Indeterminada], [1], [0], [*11*], [0],
  [No aplicable], [0], [0], [12], [*0*],
), caption: [Matriz de confusión por condición. Las filas representan las anotaciones y las columnas las predicciones con umbral de 0,70.])

Solo 11 de las 34 decisiones indeterminadas correspondían a perfiles incompletos, ya que las demás se repartían entre 11 casos resolubles y 12 textos administrativos. En el único perfil incompleto que dio por válido, el modelo asignó al cumplimiento una puntuación de 0,95 pese a conocer solo la actividad y la ubicación de la entidad, sin saber qué tipo de proyecto proponía.

#comparacion((
  ([Cumple], 75, 55.6),
  ([Incumple], 90.9, 80),
  ([Indeterminada], 55.2, 47.8),
  ([No aplicable], 47.6, 0),
), ([Clase más probable], [Umbral de 0,70]), [F1 por clase en porcentaje al aplicar dos reglas a las mismas puntuaciones.])

Al exigir una puntuación de 0,70, la exactitud global bajó del 66,7 % al 50 %. El umbral permitió reconocer tres perfiles incompletos más, pero dejó pendientes seis casos que antes se resolvían correctamente y los cinco textos que se reconocían como no aplicables.

Cuando queda una condición pendiente y ningún incumplimiento confirmado, la convocatoria sigue visible como *preliminarmente elegible*. Si falta un dato del perfil, las #link(<seguimiento>)[preguntas de seguimiento] permiten aportarlo y repetir la evaluación.

== Ordenación de convocatorias <res-orden>

Para cada uno de los 16 perfiles se ordenan las mismas 12 candidatas por afinidad semántica y se repite la ordenación asignando a la elegibilidad un peso de 0,25. Cada candidata recibe una condición de referencia para que los errores de extracción no alteren la comparación.

#ejemplo([La convocatoria de referencia conserva el primer puesto], [
*Descripción.* «English farming business conducting on-farm agricultural trials».

«Full ADOPT Grant: Round 11» quedó en primer lugar tanto por afinidad semántica como al incorporar la elegibilidad.
])

Además de comparar los aciertos en primera posición y entre las tres primeras, se calcula el MRR de cada ordenación.

La *ganancia acumulada descontada normalizada* (NDCG\@3) permite detectar cambios de orden entre las tres primeras candidatas. Se promedian las puntuaciones de los perfiles, que aportan 1, 0,63 o 0,50 si la referencia queda primera, segunda o tercera, respectivamente, y cero en los demás casos.

La búsqueda semántica situó la referencia en primer lugar para los 16 perfiles. Al incorporar la elegibilidad, 13 referencias conservaron el primer puesto y 3 pasaron al segundo, un cambio que habría pasado inadvertido si solo se hubieran contado los aciertos entre las tres primeras.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Ordenación], [Primera], [Tres primeras], [MRR], [NDCG\@3]),
  [Semántica], [16/16], [16/16], [1,000], [1,000],
  [Híbrida], [13/16], [16/16], [0,906], [0,931],
), caption: [Posición del objetivo con las mismas 12 candidatas por perfil.])

En uno de esos cambios competían dos convocatorias que admitían el mismo tipo de entidad. Como el modelo dio por cumplido el requisito de una y dejó pendiente el de la otra, la ventaja en elegibilidad bastó para situar en cabeza la opción menos afín al proyecto.

La #link(<panel>)[comparación entre las seis fuentes] repite la prueba con otros perfiles.

== Consulta documental <res-consulta>

Cuando una pregunta queda sin respuesta, puede que el dato falte en la fuente o que el buscador haya omitido el pasaje que lo contiene. Para descartar esta segunda posibilidad, la aplicación recibe directamente el resumen sobre el que se formula la pregunta.

De las 24 preguntas sobre 12 resúmenes, 16 se pueden contestar a partir del texto y 8 solicitan información que falta en él.

#ejemplo([Una respuesta que conserva la fecha, la hora y la zona horaria], [
Al preguntarle «When does the call close?» sobre «Full ADOPT Grant: Round 11», el sistema respondió que el plazo terminaba el 3 de febrero de 2027 a las 11:00, hora del Reino Unido, y citó la línea del resumen donde figuraba el plazo.
])

Una respuesta sin afirmaciones verificadas cuenta como *abstención*, lo que supone un acierto si falta el dato y un error si el resumen lo contiene. Como es posible formular una afirmación verificable sin aportar el dato solicitado, en la comparación entre portales se comprueba además si la respuesta es correcta.

#figure(table(
  columns: (1fr, auto, auto, auto),
  align: (left, right, right, right),
  table.header([Dato solicitado], [Preguntas], [Con afirmaciones], [Abstenciones]),
  [Presente en el resumen], [16], [15], [1],
  [Ausente del resumen], [8], [1], [7],
  [*Total*], [24], [16], [8],
), caption: [Disponibilidad del dato y respuesta tras la verificación de citas.])

Cuando el resumen contenía el dato solicitado, la aplicación respondió a 15 de las 16 preguntas. Cuando faltaba, se abstuvo en 7 de 8 ocasiones.

Las 16 respuestas sumaron 50 afirmaciones. En la única respuesta a una pregunta sin respaldo, el sistema citó el presupuesto de toda la convocatoria y aclaró que desconocía el máximo por proyecto. El recuento la clasifica como respuesta porque contiene una afirmación verificada, aunque la cuantía solicitada quedó sin precisar.

#pagebreak(weak: true)
== Comparación entre las seis fuentes <panel>

Un asistente de IA preparó el mismo número de casos por portal a partir de textos de la BDNS en castellano, UKRI, Wellcome y Funding & Tenders en inglés, ACCIÓ en catalán y SPRI en euskera.

#figure(table(
  columns: (1.42fr, 2fr, auto),
  align: (left, left, right),
  table.header([Tarea], [Por fuente], [Total]),
  [Clasificación], [3 convocatorias y 3 controles], [36 textos],
  [Atributos], [3 para descubrir el esquema y otras 3 para evaluarlo], [36 fichas],
  [Extracción de evidencias], [3 pasajes con requisitos y 1 sin ellos], [24 pasajes],
  [Recuperación], [3 fichas en 4 lenguas de consulta], [72 búsquedas],
  [Elegibilidad], [2 fichas con 4 casos cada una], [48 decisiones],
  [Ordenación], [2 perfiles ante 12 candidatas], [12 perfiles],
  [Consulta], [2 preguntas con respuesta y 2 sin ella], [24 preguntas],
), caption: [Distribución de los casos en la comparación por fuente. Las filas comparten fichas.])

Cada ayuda se busca en cuatro lenguas, primero entre 18 resúmenes y después entre 494. Para evaluar la extracción se proporciona el pasaje anotado junto con la etiqueta inglesa y, si el resumen omite el requisito, se añade el texto literal de la ficha. Las condiciones, los perfiles y las preguntas se presentan en la lengua del portal.

Para evaluar el seguimiento se simuló una condición pendiente cada vez en el catálogo y se comprobó si la primera pregunta propuesta permitía aclararla. En la consulta documental se verificaron el texto y la dirección de cada cita, y un asistente de IA cotejó el dato solicitado, su sentido y sus unidades con la referencia.

Dado que el número de campos y oraciones varía entre fuentes, se suman los aciertos y los casos de cada portal antes de calcular las proporciones. Los resultados se presentan por separado para evitar contar dos veces las fichas y consultas que ambos bancos comparten.

#pagebreak(weak: true)
=== Clasificación y extracción

El clasificador acertó en *28 de 36 textos*, con seis convocatorias válidas rechazadas y dos controles aceptados por error. En ACCIÓ, donde se rechazaron los seis textos, los tres aciertos correspondieron a los controles y se perdieron todas las convocatorias.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Fuente], [Clasificación], [Atributos], [Hechos], [Antes], [Después]),
  [BDNS], [4/6], [0/3], [3/3], [3/3], [3/3],
  [UKRI], [6/6], [6/12], [1/5], [5/5], [5/5],
  [Wellcome], [5/6], [2/6], [0/5], [6/6], [5/6],
  [Portal UE], [6/6], [6/12], [0/4], [4/4], [4/4],
  [ACCIÓ], [3/6], [2/4], [0/7], [7/7], [7/7],
  [SPRI], [4/6], [0/6], [0/6], [6/6], [0/6],
  [*Total*], [*28/36*], [*16/43*], [*4/30*], [*31/31*], [*24/31*],
), caption: [Aciertos de clasificación y cobertura de atributos con etiquetas fijas, hechos con límites exactos y oraciones pertinentes antes y después del filtrado.])

*Redundancia.* De las 28 oraciones anotadas que aparecían en los bloques finales, 24 eran pertinentes y cuatro ajenas al requisito, sin que ninguna se repitiera literalmente dentro del mismo caso.

*Extracción de atributos.* El esquema fijo recuperó 16 de los 43 intervalos anotados y añadió 48 sin correspondencia, con una precisión del 25,0 % y una F1 del 29,9 %. El esquema descubierto recuperó 8 de los 43, todos plazos de cierre, y añadió 80 intervalos sin correspondencia. Su precisión fue del 9,1 % y su F1, del 12,2 %.

*Extracción de requisitos.* Con el pasaje correcto como entrada, el extractor conservó las 31 oraciones pertinentes en sus bloques iniciales. La selección de evidencias mantuvo 24 de ellas (77,4 %), por encima del 75 % que exige el OE3.

Seis de las siete pérdidas se concentraron en SPRI, donde el filtro descartó todas las oraciones pertinentes pese a haber recibido el pasaje correcto. Con el criterio de coincidencia exacta se recuperaron 4 de los 30 hechos anotados. La cobertura de las oraciones muestra cuánta información llegó al lector incluso dentro de bloques más amplios.


#pagebreak(weak: true)
=== Recuperación <panel-rec>

La búsqueda vectorial colocó la referencia en primer lugar en 47 de las 72 consultas al comparar las 18 fichas entre sí. Al incluir las 494 candidatas, conservó *43 primeros puestos*, frente a los 19 de BM25. Las 38 consultas que coincidían con el ensayo multilingüe anterior reprodujeron la misma posición vectorial en el catálogo completo.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Fuente del objetivo], [BM25 \@1], [BM25 \@3], [Vectorial \@1], [Vectorial \@3]),
  [BDNS], [6], [10], [9], [9],
  [UKRI], [2], [3], [5], [7],
  [Wellcome], [3], [3], [3], [6],
  [Portal UE], [3], [3], [7], [8],
  [ACCIÓ], [3], [5], [11], [11],
  [SPRI], [2], [3], [8], [9],
  [*Total*], [*19*], [*27*], [*43*], [*50*],
), caption: [Aciertos entre 494 candidatas en primera posición y entre las tres primeras. Cada fuente aporta 12 búsquedas, 4 por ficha.])

#comparacion((
  ([Castellano], 16.7, 83.3),
  ([Inglés], 55.6, 77.8),
  ([Catalán], 22.2, 44.4),
  ([Euskera], 11.1, 33.3),
), ([BM25], [EmbeddingGemma]), [Porcentaje de primeros puestos según la lengua de la consulta. Cada fila incluye los mismos 18 objetivos de las seis fuentes.])

De las 72 consultas, ambos métodos acertaron en 16 y fallaron en 26. La búsqueda vectorial resolvió otras 27 que BM25 falló, mientras que BM25 acertó en exclusiva en tres, todas en inglés. La ventaja vectorial fue de 33,3 puntos porcentuales, con un intervalo del 95 % de 19,4 a 47,2 puntos al remuestrear 10 000 veces las fichas dentro de cada fuente junto con sus cuatro consultas.

En las consultas en euskera, el método vectorial acertó en las 3 fichas de SPRI y en 3 de las otras 15. Solo SPRI publica en euskera, lo que impide separar el efecto de la lengua del de la fuente.


#pagebreak(weak: true)
=== Elegibilidad y consulta <panel-consulta>

*Elegibilidad.* Con el umbral de 0,70 *no hubo confusiones entre «cumple» e «incumple»*, aunque solo se resolvieron 12 de los 24 casos con datos suficientes. Entre los que quedaron pendientes había 8 incumplimientos y 4 cumplimientos.

#figure(table(
  columns: (1fr, auto, auto),
  align: (left, right, right),
  table.header([Resultado], [Clase más probable], [Umbral de 0,70]),
  [Cumplimientos confirmados], [11/12], [8/12],
  [Incumplimientos detectados], [7/12], [4/12],
  [Incumplimientos dados por válidos], [3/12], [0/12],
  [Cumplimientos rechazados], [0/12], [0/12],
  [Perfiles incompletos reconocidos], [8/12], [12/12],
  [Textos sin requisito reconocidos], [7/12], [0/12],
), caption: [Efecto del umbral en la comparación entre seis portales. Las filas tercera y cuarta cuentan errores sobre los mismos casos de las dos primeras.])

Sin umbral, el modelo dio por válidos tres incumplimientos, entre ellos el de un proyecto que destinaba el 40 % del presupuesto a consultoría cuando el máximo era del 25 %. Al exigir una confianza de 0,70, ese caso quedó pendiente, al igual que los 12 textos administrativos. La exactitud bajó del 68,8 % al 50 %, en ambos casos por debajo del 70 % exigido en el OE4.

De ocho casos por portal, se acertaron cinco en UKRI y Wellcome, cuatro en la BDNS, el portal europeo y ACCIÓ y dos en SPRI. En SPRI las ocho decisiones fueron indeterminadas.

*Ordenación.* Las 12 referencias ocuparon el primer puesto tanto con la búsqueda semántica como al incorporar la elegibilidad.

*Seguimiento.* El sistema ofreció una pregunta vinculada en 381 de los 387 casos del catálogo (98,4 %) sin volver a proponer ninguna que ya se hubiera contestado. Los seis casos restantes carecían de pregunta asociada.

*Consulta.* Aunque las 47 citas de las 14 respuestas coincidían con el texto y la dirección de sus resúmenes, solo 10 de las 12 consultas con respaldo obtuvieron el dato correcto. En Startup Capital se describió la finalidad de la ayuda sin mencionar el límite de 18 meses, mientras que en Renove Smart Industry se atribuyó el 25 % a un concepto distinto de la consultoría. En las dos preguntas sin respaldo que recibieron respuesta, ambas de SPRI, se citaron otras condiciones del programa.

#ejemplo([El sistema identifica el umbral y su excepción en Wellcome], [
*Pregunta.* ¿A partir de qué gasto anual se revisa la solicitud con más detalle en «Wellcome Career Development Awards»?

*Respuesta.* El sistema indicó que un gasto anual superior a 250 000 libras se somete a una revisión adicional y precisó que ese cálculo excluye el salario del solicitante. Citó los pasajes del resumen que indicaban el umbral y la revisión adicional.
])
