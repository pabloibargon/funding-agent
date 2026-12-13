#import "../assets/graficos.typ": comparacion
= Resultados

== Navegación y reconocimiento de oportunidades

Las siete pruebas de Crawlstr finalizaron correctamente. Tres comprueban la resolución de referencias, la representación textual y la exclusión de enlaces omitidos de la lista de acciones. Dos verifican que el localizador conserva el orden y la pertenencia de los elementos y que vuelve a funcionar después de recargar la página. Las dos restantes utilizan el servicio local de decisión para resolver el consentimiento, descubrir registros y avanzar por el listado.

En la prueba de pertenencia se rechazan tres alternativas que podrían parecer razonables si solo se comprobara el tamaño del resultado. Una invierte el orden, otra incluye una promoción y la última mezcla una convocatoria con un elemento de una sección complementaria. Al recargar, el mismo localizador pasa de identificar dos registros a recuperar tres diferentes. En la prueba de paginación el agente llega a una segunda página, reproduce el avance hasta la tercera y detecta allí el final.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Idioma], [VP], [FP], [FN], [Precisión], [Exhaustividad], [F1]),
  [Inglés], [6], [0], [2], [100,0 %], [75,0 %], [85,7 %],
  [Español], [4], [1], [4], [80,0 %], [50,0 %], [61,5 %],
  [*Total*], [10], [1], [6], [90,9 %], [62,5 %], [74,1 %],
), caption: [Clasificación individual de 32 ejemplos de oportunidad.])

En el banco bilingüe se clasificaron correctamente 25 de los 32 textos. El modelo aceptó once, de los que diez eran oportunidades. De las dieciséis oportunidades de referencia se perdieron seis. La diferencia entre precisión y exhaustividad muestra el riesgo de usar la aceptación individual como filtro definitivo de entrada al catálogo.

El único falso positivo, `es01`, anunciaba una resolución definitiva y una lista de suplentes. En sentido inverso, los casos `en14` y `es14` ofrecían financiación a entidades que no la habían recibido en una ronda anterior. En ambos textos, la referencia a una adjudicación pasada forma parte de la condición de una nueva oportunidad. El clasificador rechazó los dos. La relación temporal entre las ediciones constituye una pista útil para una futura revisión de la definición de registro.

#pagebreak(weak: true)
== Campos descubiertos y valores extraídos

El descubrimiento recuperó en ambos idiomas las cinco categorías anotadas en desarrollo. En español se conservaron beneficiarios, intensidad de ayuda, plazo, presupuesto y título de la convocatoria. Al aplicar el esquema a los veinticuatro resúmenes reservados se localizaron correctamente 85 de los 96 intervalos de referencia. Con las cinco etiquetas fijas en inglés se recuperaron 87. En ambas variantes se obtuvieron dieciséis intervalos sobrantes y doce fichas con coincidencia completa.

#comparacion((
  ([Beneficiarios], 92.7, 95.5),
  ([Presupuesto], 94.7, 88.2),
  ([Plazo], 71.1, 71.1),
  ([Intensidad], 100, 97.0),
  ([Título], 83.7, 82.9),
), ([Etiquetas fijas], [Etiquetas descubiertas]), [F1 por campo en los 24 resúmenes de prueba. Escala porcentual de 0 a 100.])

La F1 global pasa del 87,4 % con etiquetas fijas al 86,3 % con etiquetas descubiertas. El promedio oculta cambios de signo. En beneficiarios se recuperan dos valores correctos adicionales con el esquema descubierto. En presupuesto se pierden tres. La diferencia por idioma sigue un patrón parecido. En español la F1 pasa del 86,9 % al 88,7 %, mientras que en inglés pasa del 88,0 % al 84,0 %.

El plazo concentra once de los dieciséis intervalos sobrantes en cada variante. En `es16`, la ficha ficticia Faro Claro contiene una apertura el 2 de enero y un cierre el 9 de abril de 2031. Se identificaron ambas fechas como plazos. En `es20` se seleccionó una fecha de actualización del portal. En estos casos, el intervalo de caracteres corresponde a una fecha bien formada. El error aparece al asignarle la función de cierre de solicitudes.

#pagebreak(weak: true)
== Enunciados, hechos y pérdidas de información

La segmentación recuperó los 34 límites de oración anotados e introdujo dos divisiones adicionales tras las abreviaturas «pág.» y «art.» en español. La F1 de segmentación fue del 97,1 %. Pasar de límites a contenido informativo resultó más difícil. Se recuperaron 34 de las 38 oraciones relevantes, con diez enunciados adicionales.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Unidad], [VP], [FP], [FN], [P], [R], [F1]),
  [Oraciones], [34], [10], [4], [77,3 %], [89,5 %], [82,9 %],
  [Hechos iniciales], [24], [20], [4], [54,5 %], [85,7 %], [66,7 %],
  [Hechos finales], [23], [10], [5], [69,7 %], [82,1 %], [75,4 %],
), caption: [Efecto de puntuar por hecho y de aplicar la agrupación y el filtrado.])

Las mismas 44 predicciones iniciales contienen 34 oraciones acertadas y 24 hechos distintos acertados. Al agrupar y filtrar se reducen a 33 predicciones. Se eliminan diez excesos a cambio de perder un hecho adicional. El número de casos completamente correctos pasa de seis a doce. La mejora de 8,7 puntos de F1 por hecho se explica sobre todo por la ganancia de precisión.

#comparacion((
  ([Elegibilidad], 72.7, 85.7),
  ([Plazo], 66.7, 76.9),
  ([Presupuesto], 66.7, 72.7),
  ([Intensidad], 50.0, 44.4),
), ([Antes de agrupar y filtrar], [Salida final]), [F1 por hecho según la propiedad solicitada. Escala porcentual de 0 a 100.])

En los ocho casos de elegibilidad se mantienen los doce hechos correctos y disminuyen de nueve a cuatro las predicciones sobrantes. En los cuatro casos de intensidad solo llegan a la salida dos de los seis hechos anotados. La localización de porcentajes en los resúmenes, que había obtenido resultados altos, mide una capacidad diferente de la necesaria para conservar la regla que relaciona un porcentaje con un beneficiario o un gasto.

El caso `es05` permite localizar el fallo en dos etapas. La referencia indica una cobertura del 55 % para equipos y del 25 % para transporte. Una tercera frase menciona el porcentaje de solicitudes recibidas en abril. La extracción inicial recupera la regla de transporte y omite la de equipos. El filtro posterior elimina también la de transporte. Corregir solo el filtro permitiría recuperar uno de los dos hechos perdidos.

#pagebreak(weak: true)
== Posición del pasaje relevante

El pasaje objetivo aparece en primer lugar en treinta de las treinta y dos consultas y en segundo lugar en las dos restantes. El MRR es 0,969. La tabla desglosa las direcciones de consulta a documento.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Consulta → pasaje], [Casos], [Primer lugar], [Tres primeros], [MRR]),
  [Inglés → inglés], [8], [100 %], [100 %], [1,000],
  [Inglés → español], [8], [100 %], [100 %], [1,000],
  [Español → inglés], [8], [75 %], [100 %], [0,875],
  [Español → español], [8], [100 %], [100 %], [1,000],
  [*Total*], [32], [93,8 %], [100 %], [0,969],
), caption: [Recuperación sobre los dieciséis pasajes del banco bilingüe.])

En la consulta española sobre bibliobuses eléctricos rurales se situó primero un pasaje acerca de teleconsulta en centros rurales. En la consulta sobre revisión externa de seguridad de aplicaciones móviles se antepuso un curso de programación de aplicaciones. Los dos textos que ocuparon el primer lugar comparten vocabulario con la consulta y describen una actividad distinta. Conservar más de un candidato permitió que el pasaje buscado siguiera disponible en ambos casos.

La referencia léxica BM25 sitúa el objetivo en primer lugar en dos consultas y entre los tres primeros en siete. Su MRR es 0,230. En cinco de las dieciséis consultas monolingües y en todas las consultas entre idiomas, la pregunta y su pasaje objetivo carecen de palabras comunes tras la normalización. En esos veintiún casos la puntuación léxica del objetivo es cero y su posición entre los demás pasajes sin coincidencias depende del orden de entrada.

El contraste ayuda a interpretar el resultado vectorial. En las dieciséis consultas entre idiomas, el codificador coloca catorce objetivos en primera posición aun cuando no hay palabras compartidas. En cambio, la referencia léxica resulta especialmente desfavorecida por el diseño de estas paráfrasis. Para una búsqueda por código de convocatoria se esperaría una distribución de coincidencias muy distinta.

#pagebreak(weak: true)
== Selección de fuentes en documentación europea

El registro 117 reúne 2650 unidades de entrada entre el resumen, la ficha y los anexos. En un primer experimento se ordenaron todas por similitud con la propiedad de elegibilidad. Los 27 primeros resultados procedían de documentos. Ninguno era exclusivo del registro en el conjunto de cincuenta fichas del mismo origen utilizado para medir frecuencia.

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
== Elegibilidad y consulta documental

Las doce pruebas con respuestas controladas finalizaron correctamente. El piloto con el modelo de decisión coincidió con el estado esperado en once de los dieciséis casos. La matriz presenta los recuentos por estado de referencia.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Referencia], [Cumple], [Incumple], [No aplica], [Indeterminada]),
  [Cumple], [3], [0], [0], [1],
  [Incumple], [0], [4], [0], [0],
  [No aplica], [0], [0], [0], [4],
  [Indeterminada], [0], [0], [0], [4],
), caption: [Estados esperados por filas y decisiones de elegibilidad por columnas.])

El sistema reconoció las cuatro incompatibilidades y dejó pendientes los cuatro perfiles incompletos. Los cuatro enunciados administrativos ajenos a la elegibilidad quedaron también pendientes. El ejemplo de las cooperativas explica el quinto desacuerdo. Ante la regla que solo permite cooperativas y la declaración «Somos una cooperativa», la alternativa de cumplimiento recibió 0,420, la mayor puntuación de las cuatro. Al quedar por debajo de 0,70, la salida pasó a indeterminada.

En el piloto documental se obtuvieron tres respuestas de las cuatro posibles y cuatro abstenciones en las cuatro preguntas sin respaldo. Las tres respuestas comunicaron el dato esperado y repitieron la información en dos afirmaciones respaldadas por la misma cita. Seis afirmaciones visibles correspondían, por tanto, a tres datos distintos.

#figure(table(
  columns: (1.7fr, auto, auto, auto),
  align: (left, right, right, right),
  table.header([Tipo de pregunta], [Casos], [Con propuesta], [Con respuesta final]),
  [Dato presente], [4], [4], [3],
  [Dato ausente], [4], [2], [0],
), caption: [Preguntas con alguna afirmación generada y preguntas que superan la verificación completa.])

En las dos consultas sobre presupuesto sin información disponible, el generador devolvió una lista vacía. En las dos preguntas sobre equipos propuso afirmaciones a partir de un porcentaje de transporte. Los controles descartaron ambas respuestas. El coste de la verificación conjunta aparece en la pregunta inglesa sobre el cierre del plazo. La primera afirmación daba correctamente el 6 de mayo. La segunda añadía una observación sin cita. Al rechazarse el conjunto se perdió una respuesta que podía haberse dado con una sola frase.
