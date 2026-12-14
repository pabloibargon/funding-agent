#import "../assets/graficos.typ": comparacion
= Resultados

== Navegación y reconocimiento de oportunidades

La validación funcional superó las 23 pruebas de Crawlstr y las 38 de Funding Agent. Las primeras comprueban la interacción con el navegador, el tratamiento de documentos y el almacenamiento. Las segundas cubren la elegibilidad, el cuestionario, la ordenación, las citas y los informes. Se ejecutaron con Chromium, PostgreSQL con pgvector y los modelos locales. Estas pruebas verifican comportamientos concretos del programa. La calidad de las predicciones se mide por separado.

En la prueba de pertenencia se rechazan tres alternativas que podrían parecer razonables si solo se comprobara el tamaño del resultado. Una invierte el orden, otra incluye una promoción y la última mezcla una convocatoria con un elemento de una sección complementaria. Al recargar, el mismo localizador pasa de identificar dos registros a recuperar tres diferentes. En la prueba de paginación el agente llega a una segunda página, reproduce el avance hasta la tercera y detecta allí el final.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Fuente], [VP], [FP], [FN], [Precisión], [Exhaustividad], [F1]),
  [BDNS], [6], [5], [0], [54,5 %], [100,0 %], [70,6 %],
  [UKRI], [9], [0], [0], [100,0 %], [100,0 %], [100,0 %],
  [Wellcome], [2], [0], [1], [100,0 %], [66,7 %], [80,0 %],
  [*Total*], [17], [5], [1], [77,3 %], [94,4 %], [85,0 %],
), caption: [Clasificación individual de 36 textos. Cada fuente aporta tantos positivos como negativos.])

El clasificador acertó en *30 de 36 casos* y conservó 17 de las 18 oportunidades. Los cinco falsos positivos proceden de la BDNS. Entre ellos figuran dos subvenciones nominativas y un convenio para la apertura de una iglesia a visitas turísticas. Los textos describen financiación, pero identifican de antemano a la entidad beneficiaria. Para el solicitante, la distinción relevante es si existe una vía de participación.

El único rechazo incorrecto corresponde a Wellcome Accelerator Awards. La ficha indicaba que el plazo estaba cerrado. El criterio de anotación identifica el tipo de registro con independencia de su vigencia. Por tanto, reconocer una convocatoria y comprobar si aún admite solicitudes son decisiones separadas.

#pagebreak(weak: true)
== Extracción de atributos

Se anotaron 50 valores en 21 resúmenes reservados para la prueba. Con las cinco etiquetas fijas, el extractor identificó correctamente 18 valores y produjo 66 intervalos sobrantes. La precisión fue del 21,4 %, la exhaustividad del 36,0 % y la F1 del 26,9 %. El presupuesto destaca por encima de los demás campos.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Campo], [Anotados], [Aciertos], [Sobrantes], [Omitidos], [F1]),
  [Título], [21], [5], [5], [16], [32,3 %],
  [Solicitantes], [12], [5], [16], [7], [30,3 %],
  [Presupuesto], [8], [8], [4], [0], [80,0 %],
  [Plazo], [9], [0], [30], [9], [0,0 %],
  [Intensidad], [0], [0], [11], [0], [—],
  [*Total*], [50], [18], [66], [32], [26,9 %],
), caption: [Intervalos exactos con etiquetas fijas. Sin intensidades de referencia solo se pueden estudiar los falsos positivos.])

La recuperación de los ocho presupuestos incluye cuatro propuestas adicionales. En la ayuda de UKRI para seguridad de semiconductores, por ejemplo, el sistema asignó al presupuesto tanto el fondo total como el importe de una ayuda individual. En los plazos, una fecha de cierre sin la hora indicada en la referencia también cuenta como error.

*Descubrimiento de etiquetas.* A partir de nueve resúmenes de desarrollo se conservaron doce etiquetas entre las tres fuentes. Ninguna coincidió con las categorías de referencia a través del repertorio de equivalencias previsto. En consecuencia, ninguno de los 78 intervalos propuestos obtuvo crédito en la evaluación estricta. Parte de ellos describe atributos fuera del esquema, como la duración de la financiación y la etapa profesional en Wellcome.

El caso de UKRI permite aislar un problema de vocabulario. El sistema distinguió publicación, apertura y cierre. La etiqueta de cierre, _closing date_, faltaba entre los sinónimos de _deadline_. Al examinar esas nueve predicciones se comprueba que las nueve contienen el día correcto y tres incluyen también la hora y la zona horaria. Esta comprobación posterior explica parte del resultado y deja intacta la puntuación inicial. Para futuras comparaciones convendría fijar un vocabulario de equivalencias revisado antes de evaluar nuevas fichas.

#pagebreak(weak: true)
== Extracción de evidencias

En los 24 extractos, el segmentador recuperó las 13 fronteras internas anotadas e introdujo tres cortes adicionales. La F1 fue del 89,7 %. En la extracción posterior se observa otra dificultad. El sistema amplía el texto seleccionado para conservar el contexto, mientras que las referencias separan los requisitos que se pueden verificar de manera independiente.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Unidad], [VP], [FP], [FN], [Precisión], [Exhaust.], [F1]),
  [Enunciado inicial], [5], [11], [20], [31,2 %], [20,0 %], [24,4 %],
  [Hecho inicial], [5], [11], [19], [31,2 %], [20,8 %], [25,0 %],
  [Hecho final], [5], [11], [19], [31,2 %], [20,8 %], [25,0 %],
), caption: [Coincidencias literales con los 25 enunciados de referencia, que representan 24 hechos distintos.])

Por ejemplo, Wellcome exige dedicar al proyecto al menos el 80 % del tiempo de investigación y limita la dedicación a otras actividades cuando se solicita financiación salarial. El extractor devuelve ambas oraciones juntas. En la evaluación estricta, ese bloque produce un falso positivo y deja dos hechos sin coincidencia. El filtrado mantiene el mismo resultado que la extracción inicial.

*¿Qué información conserva el bloque?* Tras examinar las predicciones se añadió un análisis exploratorio. Se cuenta una vez cada oración anotada que aparece íntegra en la salida. También se penalizan las oraciones completas incluidas sin ser pertinentes. La referencia más sencilla consiste en entregar todo el extracto al usuario.

#comparacion((
  ([Precisión], 67.6, 89.3),
  ([Exhaustividad], 100, 100),
  ([F1], 80.6, 94.3),
), ([Extracto completo], [Evidencia final]), [Cobertura por oración dentro de los bloques, en porcentaje.])

Los bloques finales contienen las 25 oraciones pertinentes y tres de las doce ajenas al requisito. Esas tres describen el objetivo científico de la ayuda junto a un requisito institucional. La cobertura indica qué puede leer el usuario. La coincidencia estricta mide si cada hecho queda aislado para evaluarlo por separado. Ambos resultados se limitan a fragmentos ya seleccionados.

#pagebreak(weak: true)
== Recuperación bilingüe

Cada uno de los 24 resúmenes compite con los otros 23. Se busca dos veces, una en cada idioma. La comparación entre métodos muestra dónde aporta más la representación vectorial. Cuando la consulta y el registro comparten idioma, BM25 sitúa el objetivo en primer lugar en 23 de 24 ocasiones. Al cambiar de idioma lo consigue en 11.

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

En nueve consultas entre idiomas, ninguna palabra de la consulta aparece en el registro buscado. La similitud vectorial recupera los nueve. En el conjunto de consultas entre idiomas la diferencia es de *54,2 puntos porcentuales*. Al remuestrear por registro y fuente, los percentiles 2,5 y 97,5 de la diferencia son 50,0 y 62,5 puntos. Para consultas en el mismo idioma, el intervalo va de 0,0 a 12,5 puntos.

El resultado vectorial alcanza el máximo en las cuatro direcciones lingüísticas. El banco incluye pares próximos, como las dos líneas de eficiencia energética de la inteligencia artificial, pero las consultas se redactaron conociendo el destino. Ampliar el catálogo con más alternativas del mismo programa y utilizar consultas de solicitantes permitiría estudiar si se mantiene la separación observada.

#pagebreak(weak: true)
== Resultados multilingües

Al pasar de 24 a 494 candidatas, la recuperación vectorial sitúa el objetivo en primera posición en 43 de las 48 consultas originales. BM25 lo consigue en 29. Las cinco consultas en las que el objetivo pierde el primer puesto ilustran la dificultad de distinguir convocatorias próximas cuando crece el catálogo.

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

Para las doce nuevas fichas se puede comparar la misma intención de búsqueda en cuatro lenguas. El método vectorial coloca la referencia entre las tres primeras en diez de las doce consultas en catalán, euskera y castellano, y en nueve de las doce en inglés. La diferencia entre lenguas es mayor si solo se acepta el primer resultado.

#comparacion((
  ([Catalán], 33.3, 41.7),
  ([Euskera], 33.3, 66.7),
  ([Castellano], 16.7, 75),
  ([Inglés], 0, 66.7),
), ([BM25], [EmbeddingGemma]), [Aciertos en primera posición por lengua de consulta, en porcentaje. Cada fila reúne las mismas seis fichas de ACCIÓ y seis de SPRI.])

La consulta sobre la tutela de un centro BIC para crear una empresa permite ver el efecto del idioma. La ficha de Ekintzaile quedó fuera de las tres primeras posiciones en catalán, castellano e inglés. En euskera ocupó el primer puesto. Con doce objetivos, un solo acierto cambia el porcentaje de una lengua en 8,3 puntos. Estas diferencias se interpretan como casos para investigar.

#pagebreak(weak: true)
== De la convocatoria al requisito

La incorporación de doce fichas aportó 187 secciones y 283 fragmentos indexados. Siete PDF de ACCIÓ se enlazaron desde sus secciones y conservaron los números de página. En el contenido principal de las fichas de SPRI no se encontraron archivos PDF enlazados directamente. Las referencias a otras páginas web quedaron fuera de esta descarga.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Fuente], [Secciones], [Frag. HTML], [Archivos PDF], [Frag. PDF]),
  [ACCIÓ], [58], [57], [7], [112],
  [SPRI], [129], [114], [0], [0],
  [*Total*], [187], [171], [7], [112],
), caption: [Contenido incorporado a PostgreSQL. Se comprobó la presencia de vectores de 768 dimensiones en los resúmenes y fragmentos.])

*¿Se recupera la condición dentro de la ficha?* Encontrar la convocatoria correcta es solo el primer paso. Para cada página se identificó un fragmento que contiene un requisito y se midió su posición entre los fragmentos HTML. La configuración de producción conserva hasta cuatro. Por ejemplo, en Renove Smart Industry la condición sobre el centro de actividad en Euskadi ocupa el puesto 18 de 20 con ambas consultas.

#figure(table(
  columns: (1fr, auto, auto, auto),
  align: (left, left, right, right),
  table.header([Fuente], [Consulta], [Entre los cuatro primeros], [MRR]),
  [ACCIÓ], [Inglés], [3/6], [0,424],
  [ACCIÓ], [Catalán], [4/6], [0,431],
  [SPRI], [Inglés], [0/6], [0,078],
  [SPRI], [Euskera], [0/6], [0,070],
), caption: [Localización de un pasaje de referencia por ficha con la etiqueta inglesa o una consulta sobre requisitos y beneficiarios en la lengua del portal.])

En ACCIÓ, la consulta en catalán recuperó dos referencias adicionales y perdió una que se había localizado en inglés. En SPRI, cambiar la redacción dejó todos los pasajes de referencia fuera del límite. Las páginas de SPRI contienen el doble de fragmentos HTML que las de ACCIÓ. Con un presupuesto fijo de cuatro, una proporción menor de la ficha llega al extractor.

El filtro conservó 26 evidencias en tres fichas de ACCIÓ y ninguna en las seis de SPRI. Las tres referencias de ACCIÓ seleccionadas con la etiqueta inglesa aparecen en las evidencias finales. Las nueve fichas restantes se pueden localizar por su resumen, pero carecen de condiciones extraídas para valorar el perfil. Una salida vacía no implica que la ayuda esté exenta de requisitos.

#pagebreak(weak: true)
== Selección de fuentes en documentación europea

En las trazas históricas del portal europeo, el registro 117 reúne 2650 unidades de entrada entre el resumen, la ficha y los anexos. En un primer experimento se ordenaron todas por similitud con la propiedad de elegibilidad. Los 27 primeros resultados procedían de documentos. Ninguno era exclusivo del registro en el conjunto de cincuenta fichas del mismo origen utilizado para medir frecuencia.

Se ensayó una penalización que resta al coseno el término $0.15 log(f)/log(N)$, donde $f$ es el número de registros que comparten la fuente y $N$ el tamaño del conjunto. Para los documentos se utiliza la identidad del archivo y para HTML la igualdad del texto. La frecuencia media de los 27 seleccionados pasó de 39,89 a 35,04 registros. Se sustituyeron cinco fragmentos y siguieron sin aparecer fragmentos exclusivos. La penalización por frecuencia apenas cambió la procedencia de la selección.

La estrategia jerárquica planteó otra forma de utilizar la estructura de la ficha. En lugar de penalizar un archivo por compartirlo muchas oportunidades, se consideró el lugar desde el que se enlaza. Los cuatro fragmentos HTML seleccionados en cada registro remitían en conjunto a un único documento por registro. En los registros 117 y 118 se trataba del mismo documento.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Registro], [HTML], [Anexos], [Frag. de anexos], [Vinculados], [Comunes]),
  [5], [23], [13], [2824], [119], [5],
  [117], [28], [14], [2621], [110], [4],
  [118], [25], [16], [2918], [110], [4],
), caption: [Fragmentos disponibles, vinculados a las secciones elegidas y comunes a ambas selecciones de 27 pasajes documentales.])

Entre las dos estrategias coincidieron 13 de las 81 posiciones documentales consideradas como conjuntos por registro. Cada una examinó 93 entradas si se suman los fragmentos HTML. La unión de las selecciones requirió procesar 161 entradas, después de descontar los doce fragmentos HTML compartidos y las trece coincidencias documentales.

La comparación literal revela otra dimensión del resultado. Para los registros 5 y 117, la selección global comparte 23 textos de entrada sobre una unión de 39. La jerárquica produce dos conjuntos disjuntos de 31 textos. Al comparar los representantes finales después de la agrupación y el filtrado, la diferencia persiste.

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

En la comparación global de 5 y 117 hay 32 representantes comunes entre 41 textos distintos. Con la selección jerárquica se comparten tres de 116. Para 117 y 118 coinciden todas las entradas y todas las salidas dentro de cada estrategia, aunque las fichas tengan un número diferente de documentos. Esta observación sugiere que seleccionar por secciones permite diferenciar programas que remiten a anexos distintos y puede dejar sin resolver las diferencias entre oportunidades de un mismo programa.

La lectura de dos pasajes del registro 117 permite precisar qué cambia. Entre los primeros resultados globales aparece la página 41 del _Online Manual_, que remite al lector a las condiciones de la convocatoria. Entre los jerárquicos figura la página 9 del documento identificado como _Annex G_ en la ficha. Allí empieza una enumeración de países de establecimiento. La primera evidencia orienta hacia otra fuente. La segunda aporta contenido que puede motivar una pregunta sobre la entidad. La diferencia se aprecia al inspeccionar la procedencia de los enunciados, aun cuando ambos contienen términos relacionados con la elegibilidad.

Un ensayo exploratorio anterior con los registros 5, 21 y 113 permite examinar la utilidad de algunas de estas diferencias. Por registro se muestrearon dos fragmentos HTML comunes y dos documentales exclusivos de cada estrategia. De los cinco enunciados finales de la selección global, la valoración guardada clasifica uno como secundario y cuatro como ruido. Entre los quince de la selección jerárquica aparecen dos útiles para el cribado, siete secundarios y seis clasificados como ruido. En este recorte aumentan tanto los textos útiles como los irrelevantes.

#pagebreak(weak: true)
== Coste de la agrupación y sensibilidad al umbral

La validación ampliada permite comparar sobre las mismas entradas qué ocurre si se omite la agrupación. En ese caso cada enunciado se somete directamente al filtro de relevancia. Con agrupación se añaden decisiones sobre pares y se reduce el número de representantes que pasan al filtro.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Selección], [Entrada], [Pares], [Fusiones], [Relevancia], [Salida]),
  [Global sin agrupar], [129], [0], [0], [129], [119],
  [Global agrupada], [129], [138], [7], [122], [112],
  [Jerárquica sin agrupar], [200], [0], [0], [200], [190],
  [Jerárquica agrupada], [200], [259], [9], [191], [181],
), caption: [Recuento acumulado de enunciados y decisiones lógicas en los tres registros de la validación ampliada.])

En la estrategia global, la agrupación eleva el número de decisiones de 129 a 260 y reduce en siete los representantes finales. En la jerárquica se pasa de 200 a 450 decisiones y se reducen nueve representantes. Las cuatro variantes comparten resultados intermedios. El registro conjunto de red contiene 451 peticiones de decisión y ocho de representación vectorial, incluidas las operaciones realizadas para preparar las entradas.

Otro ensayo aisló la omisión de comparaciones internas al mismo fragmento sobre 48 fuentes de los registros 5, 21 y 113. Con 38 enunciados se evitaron 23 comparaciones y se añadió una decisión de relevancia. El coste estimado sin caché pasó de 60 a 38 decisiones. Las salidas finales coincidieron en dos registros. En el tercero, una relación de cobertura que antes reunía dos enunciados dejó de evaluarse.

Por último, se recalculó cuántos representantes agrupados sobrevivirían al exigir una puntuación mínima de relevancia de 0,50, 0,70 y 0,80. La selección global conserva respectivamente 95, 75 y 58 representantes. La jerárquica conserva 154, 137 y 112. La comparación cuantifica el volumen de lectura que introduce el umbral. Para elegirlo interesa conocer, además, qué condiciones se pierden al endurecerlo.

#pagebreak(weak: true)
== Elegibilidad

Se acertaron *24 de las 48 decisiones*. El sistema identificó ocho de las doce incompatibilidades y en ningún caso rechazó un perfil de otra clase. El coste de esta cautela se observa en las 34 decisiones indeterminadas. Solo once correspondían a perfiles en los que realmente faltaba información.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Referencia], [Cumple], [Incumple], [Indeterminada], [No aplicable]),
  [Cumple], [*5*], [0], [7], [0],
  [Incumple], [0], [*8*], [4], [0],
  [Indeterminada], [1], [0], [*11*], [0],
  [No aplicable], [0], [0], [12], [*0*],
), caption: [Matriz de confusión por condición. Las filas representan las anotaciones y las columnas las predicciones con umbral de 0,70.])

El único caso incompleto dado por satisfecho corresponde a una empresa agrícola inglesa. El perfil acredita actividad y ubicación, pero omite si realizará un ensayo en la explotación. La condición se dio por cumplida con una puntuación de 0,95. Elevar el umbral por sí solo difícilmente resolvería una interpretación de este tipo.

#comparacion((
  ([Cumple], 75, 55.6),
  ([Incumple], 90.9, 80),
  ([Indeterminada], 55.2, 47.8),
  ([No aplicable], 47.6, 0),
), ([Clase más probable], [Umbral de 0,70]), [F1 por clase en porcentaje al aplicar dos reglas a las mismas puntuaciones.])

Como análisis de sensibilidad, se recalculó la decisión eligiendo siempre la clase más probable. Los aciertos subieron a 32 de 48, pero la identificación de perfiles incompletos bajó de once a ocho. La comparación muestra qué se gana y qué se pierde al reservar la decisión. Para elegir un umbral de producción haría falta una muestra de calibración separada.

Estas cifras se refieren a requisitos individuales. Una condición pendiente puede dar lugar a una convocatoria preliminarmente elegible cuando no hay incumplimientos concluyentes. El estado global se calcula después de evaluar las condiciones disponibles.

#pagebreak(weak: true)
== Ordenación de convocatorias

La búsqueda semántica situó la referencia en primer lugar en los 16 perfiles. Al incorporar la valoración de elegibilidad, trece referencias conservaron la primera posición y tres pasaron a la segunda. La recuperación entre las tres primeras permanece constante y oculta ese cambio de orden.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Ordenación], [Primera], [Tres primeras], [MRR], [NDCG\@3]),
  [Semántica], [16/16], [16/16], [1,000], [1,000],
  [Híbrida], [13/16], [16/16], [0,906], [0,931],
), caption: [Posición del objetivo con las mismas doce candidatas por perfil.])

En el perfil de una universidad interesada en la segunda línea de eficiencia energética de IA, la primera línea obtuvo 0,841 puntos y la segunda 0,763. Ambas admitían universidades. El evaluador dio por cumplido el requisito de la primera y dejó pendiente el de la segunda. Esa diferencia bastó para invertir la preferencia temática explícita del perfil.

Los otros dos cambios afectaron a astronomía y a Wellcome Accelerator Awards. La muestra favorece la búsqueda temática porque los perfiles se redactaron conociendo el objetivo y solo se evaluó un requisito por convocatoria. Para medir cuándo compensa la ponderación híbrida harían falta perfiles con incompatibilidades verificadas y varias alternativas pertinentes por perfil.

== Consulta documental

#figure(table(
  columns: (1fr, auto, auto, auto),
  align: (left, right, right, right),
  table.header([Dato solicitado], [Preguntas], [Con afirmaciones], [Abstenciones]),
  [Presente en el resumen], [16], [15], [1],
  [Ausente del resumen], [8], [1], [7],
  [*Total*], [24], [16], [8],
), caption: [Disponibilidad del dato y respuesta tras la verificación de citas.])

La única abstención ante un dato disponible afectó a la ayuda individual para seguridad de semiconductores. El resumen indicaba 240 000 libras. En sentido inverso, al preguntar por el máximo por proyecto de Full ADOPT, el sistema citó el fondo total de cinco millones de libras y aclaró que el resumen no especificaba el límite individual. La salida contiene afirmaciones, aunque reconoce la ausencia del dato.

Las dieciséis respuestas sumaron 50 afirmaciones. Una respuesta puede incluir detalles ajenos a la pregunta. Por ejemplo, al consultar la duración de Wellcome Accelerator Awards se mencionaron también la frecuencia y la admisión de cosolicitantes. La tabla mide la abstención. La presencia de afirmaciones por sí sola no acredita su fidelidad ni su pertinencia.

#pagebreak(weak: true)
== Comparación por fuente

=== Clasificación y extracción

Al dar el mismo peso a las seis fuentes, el clasificador acertó en *28 de 36 textos*. Aceptó doce de las dieciocho convocatorias y dos de los dieciocho controles. Los tres aciertos de ACCIÓ corresponden al rechazo de controles. El clasificador descartó también las tres convocatorias de ese portal. En SPRI reconoció una de las tres.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Fuente], [Clasificación], [Cortes], [Atributos], [Hechos], [Antes], [Después]),
  [BDNS], [4/6], [0/1], [0/3], [3/3], [3/3], [3/3],
  [UKRI], [6/6], [2/2], [6/12], [1/5], [5/5], [5/5],
  [Wellcome], [5/6], [5/5], [2/6], [0/5], [6/6], [5/6],
  [Portal UE], [6/6], [3/3], [6/12], [0/4], [4/4], [4/4],
  [ACCIÓ], [3/6], [7/7], [2/4], [0/7], [7/7], [7/7],
  [SPRI], [4/6], [4/4], [0/6], [0/6], [6/6], [0/6],
  [*Total*], [*28/36*], [*21/22*], [*16/43*], [*4/30*], [*31/31*], [*24/31*],
), caption: [Aciertos de clasificación y cobertura de las anotaciones. Los atributos utilizan etiquetas fijas. Los hechos exigen coincidencia exacta. Las dos últimas columnas cuentan oraciones pertinentes incluidas en los bloques antes y después del filtrado.])

*Extracción de atributos.* El esquema fijo recuperó 16 intervalos de los 43 anotados y añadió 48 sin correspondencia. Su precisión fue del 25,0 % y su F1, del 29,9 %. Con las etiquetas descubiertas se generaron 88 intervalos y ninguno coincidió a la vez en campo y límites con la referencia.

Una de las causas se aprecia en los calendarios. El portal europeo utiliza _deadline date_ y UKRI, _closing date_. El repertorio de equivalencias admitía _deadline_ y _application deadline_, pero dejó fuera ambas expresiones. El resultado depende tanto de la identificación del valor como del vocabulario utilizado para evaluarlo.

*Extracción de requisitos.* Cuando se proporciona el pasaje correcto, los bloques iniciales contienen las 31 oraciones pertinentes. Tras el filtrado quedan 24. En ACCIÓ se conservan las siete oraciones, aunque ninguna queda aislada con los límites exactos del hecho anotado.

En SPRI se pierde la totalidad de las seis oraciones pertinentes durante el filtrado. El motivo de una salida vacía depende, por tanto, del punto del proceso que se observe. En el recorrido desde la ficha faltaban los pasajes de referencia entre los cuatro seleccionados. Al entregar directamente los pasajes al extractor, los requisitos aparecen en la primera salida y se descartan después.

#pagebreak(weak: true)
=== Recuperación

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
), caption: [Aciertos entre 494 candidatas en primera posición y entre las tres primeras. Cada fuente aporta doce búsquedas, cuatro por ficha.])

#comparacion((
  ([Castellano], 16.7, 83.3),
  ([Inglés], 55.6, 77.8),
  ([Catalán], 22.2, 44.4),
  ([Euskera], 11.1, 33.3),
), ([BM25], [EmbeddingGemma]), [Porcentaje de primeros puestos según la lengua de la consulta. Cada fila incluye los mismos 18 objetivos de las seis fuentes.])

La ventaja global de la búsqueda vectorial fue de 33,3 puntos porcentuales. Al remuestrear las fichas dentro de cada fuente 10 000 veces, manteniendo juntas sus cuatro consultas, los percentiles 2,5 y 97,5 fueron 19,4 y 47,2 puntos.

Importa distinguir la lengua de la consulta de la fuente buscada. En euskera se recuperaron en primera posición las tres fichas de SPRI y solo tres de los quince objetivos externos. En los doce fallos, el primer puesto lo ocupó una ficha de SPRI en nueve ocasiones y una de ACCIÓ en las otras tres. Por ejemplo, al buscar los premios de fotografía de Almoradí en euskera, BM25 situó la convocatoria en segundo lugar y el método vectorial, en el noveno.

#pagebreak(weak: true)
=== Elegibilidad y consulta

La evaluación de requisitos acertó en *24 de 48 casos*. Se identificaron ocho de los doce perfiles que cumplían la condición, cuatro de los doce que la incumplían y los doce que carecían de información suficiente. Los doce textos que no imponían un requisito se clasificaron como indeterminados.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Fuente], [Elegibilidad], [Objetivo en 1.ª posición], [Con dato], [Sin dato]),
  [BDNS], [4/8], [2/2], [2/2], [2/2],
  [UKRI], [5/8], [2/2], [2/2], [2/2],
  [Wellcome], [5/8], [2/2], [2/2], [2/2],
  [Portal UE], [4/8], [2/2], [2/2], [2/2],
  [ACCIÓ], [4/8], [2/2], [2/2], [2/2],
  [SPRI], [2/8], [2/2], [2/2], [0/2],
  [*Total*], [*24/48*], [*12/12*], [*12/12*], [*10/12*],
), caption: [Decisiones correctas, objetivos en primer lugar y comportamiento en consulta. «Con dato» cuenta salidas con alguna afirmación. «Sin dato» cuenta abstenciones.])

*Ordenación.* Tanto la similitud vectorial como la puntuación híbrida situaron las doce referencias en primer lugar. Los perfiles describen proyectos concretos, como renovar maquinaria industrial o financiar una explotación ganadera. Esa especificidad facilita la identificación temática incluso si la valoración del requisito queda pendiente.

*Elegibilidad.* En SPRI, el sistema devolvió una decisión indeterminada en los ocho casos. Los dos aciertos corresponden a perfiles incompletos. En el ejemplo de Renove Smart Industry, declarar que la asesoría suponía un 25 % o un 40 % del presupuesto produjo la misma decisión que omitir ese dato.

*Consulta.* El sistema emitió 47 afirmaciones en catorce respuestas. Las dos preguntas sin respaldo que recibieron una respuesta se referían al plazo de Ekintzaile y al mínimo de empleados de Renove Smart Industry. En ambos casos se citaron otras condiciones del programa.

La presencia de una cita literal tampoco garantiza una interpretación correcta. En Startup Capital, la respuesta describió a las empresas destinatarias sin indicar el límite de 18 meses solicitado. En Renove Smart Industry, la cita exigía un proyecto superior a 50 000 euros y la respuesta afirmó que se admitían proyectos por debajo de ese importe. El verificador aceptó la afirmación y marcó la respuesta como completa.
