#import "../assets/figuras.typ": ejemplo
#import "../assets/graficos.typ": comparacion
= Resultados <resultados>

== Navegación <res-nav>

Se superaron las 23 pruebas funcionales de Crawlstr y las 38 de Funding Agent. La prueba sobre copias de listados reales comparó el descubrimiento de una colección en la primera página con la aplicación de selectores guardados en visitas anteriores.

#figure(table(
  columns: (1fr, auto, auto, auto),
  table.header([Fuente], [Descubrimiento], [Reutilización], [Páginas recorridas]),
  [UKRI], [10/10], [30/30], [3/3],
  [Wellcome], [0/6], [6/6], [1/1],
  [SPRI], [0/10], [2/10], [1/1],
), caption: [Direcciones recuperadas en cada fase y páginas visitadas dentro de la muestra.])

En UKRI se reprodujeron dos avances consecutivos. En Wellcome el selector guardado recuperó las seis fichas aunque el nuevo intento de descubrimiento no produjo una colección utilizable. En SPRI el selector abarcó el segundo grupo de ayudas y dejó fuera las ocho del primero. El navegador detectó las tres modificaciones que invalidaban el selector y conservó la misma secuencia en los tres controles.

*Procedencia documental.* En la copia del catálogo se verificaron las 10 392 asociaciones de fragmentos con secciones y las 14 257 con anexos. Las 24 649 permitieron identificar la ficha de origen y la posición del texto en la fuente.

== Clasificación de convocatorias

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Fuente], [VP], [FP], [FN], [Precisión], [Exhaustividad], [F1]),
  [BDNS], [6], [5], [0], [54,5 %], [100,0 %], [70,6 %],
  [UKRI], [9], [0], [0], [100,0 %], [100,0 %], [100,0 %],
  [Wellcome], [2], [0], [1], [100,0 %], [66,7 %], [80,0 %],
  [*Total*], [17], [5], [1], [77,3 %], [94,4 %], [85,0 %],
), caption: [Clasificación individual de 36 textos. Cada fuente aporta tantos positivos como negativos.])

El clasificador acertó en *30 de 36 casos*. Conservó 17 de las 18 convocatorias y aceptó por error cinco textos. Entre estos últimos había subvenciones con un beneficiario ya designado. Aunque describen una ayuda económica, el lector carece de una vía para solicitarla.

El único rechazo incorrecto correspondía a una convocatoria cuyo plazo había vencido. La anotación distingue el tipo de publicación de su vigencia. Una convocatoria sigue perteneciendo a esa categoría una vez cerrado el plazo.

== Extracción de atributos <res-atributos>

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

El extractor encontró los ocho presupuestos anotados y añadió cuatro importes que correspondían a otros conceptos. En las fechas de cierre ocurrió el problema inverso. En ocasiones se recuperó el día y quedó fuera la hora que completaba el plazo.

*Descubrimiento de etiquetas.* El sistema propuso doce campos a partir de nueve resúmenes de desarrollo. Al aplicarlos al conjunto de prueba obtuvo 78 intervalos. Ninguno coincidió a la vez con la categoría y los límites exigidos por la referencia.

Parte de la diferencia procede del vocabulario utilizado para describir los campos. El evaluador admite una lista de sinónimos para cada categoría. Una etiqueta ausente de esa lista queda fuera del recuento de aciertos aunque el valor extraído sea correcto.

#ejemplo([Un mismo plazo con dos etiquetas], [
La referencia utiliza _deadline_ y el extractor propuso _closing date_. Al revisar las nueve fechas que recibieron esta etiqueta, se comprobó que todas contenían el día correcto. Tres incluían también la hora y la zona horaria. La lista de equivalencias utilizada en la prueba dejó fuera esa expresión.
])

El efecto de estos errores depende del uso que se haga de los atributos. La extracción de campos es experimental. Para valorar la elegibilidad, Funding Agent utiliza los #link(<intervalos>)[pasajes de las bases] que expresan cada requisito. Así, un importe asignado al campo equivocado queda fuera del cálculo de la recomendación.

#pagebreak(weak: true)
== Segmentación de los pasajes

En los 24 extractos, el segmentador recuperó las 13 fronteras internas anotadas e introdujo tres cortes adicionales. La F1 fue del 89,7 %.

== Extracción de evidencias <res-evidencias>

El sistema amplía el texto seleccionado para conservar el contexto, mientras que las referencias separan los requisitos que se pueden verificar de manera independiente.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right, right),
  table.header([Unidad], [VP], [FP], [FN], [Precisión], [Exhaust.], [F1]),
  [Enunciado inicial], [5], [11], [20], [31,2 %], [20,0 %], [24,4 %],
  [Hecho inicial], [5], [11], [19], [31,2 %], [20,8 %], [25,0 %],
  [Hecho final], [5], [11], [19], [31,2 %], [20,8 %], [25,0 %],
), caption: [Coincidencias literales con los 25 enunciados de referencia, que representan 24 hechos distintos.])

Al reunir dos obligaciones en un párrafo, el extractor puede conservar su contenido y perder ambas coincidencias literales. Esto explica parte de la diferencia entre el resultado de la tabla y la información que recibe el lector.

*¿Qué información conserva el bloque?* Tras examinar las predicciones se añadió un análisis exploratorio. Se cuenta una vez cada oración anotada que aparece íntegra en la salida. También se penalizan las oraciones completas incluidas sin ser pertinentes. La referencia más sencilla consiste en entregar todo el extracto al usuario.

#comparacion((
  ([Precisión], 67.6, 89.3),
  ([Exhaustividad], 100, 100),
  ([F1], 80.6, 94.3),
), ([Extracto completo], [Evidencia final]), [Cobertura por oración dentro de los bloques, en porcentaje.])

Los bloques finales contienen las 25 oraciones pertinentes. De las doce ajenas al requisito, solo se conservan tres. Estas describen el objetivo científico de la ayuda y aparecen junto a una condición sobre la entidad solicitante.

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

La distancia entre métodos aumenta cuando la consulta y la ficha están en lenguas distintas. En nueve búsquedas, la consulta y el resumen carecían de palabras en común. El método vectorial recuperó las nueve referencias.

En el conjunto de consultas entre idiomas, la ventaja en primera posición fue de *54,2 puntos porcentuales*. El intervalo obtenido por remuestreo va de 50,0 a 62,5 puntos. Cuando la consulta y la ficha comparten idioma, el intervalo se reduce a entre 0,0 y 12,5 puntos.

La #link(<res-multi>)[prueba con 494 candidatas] permite comprobar si esta ventaja se mantiene al ampliar el catálogo.

#pagebreak(weak: true)
== Recuperación multilingüe <res-multi>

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
), ([BM25], [EmbeddingGemma]), [Aciertos en primera posición por lengua de consulta, en porcentaje. Cada fila reúne las mismas doce fichas de los dos portales.])

Cada lengua se evaluó con las mismas doce convocatorias. Basta con que una ficha pase del primer al segundo puesto para que la tasa de aciertos en primera posición cambie 8,3 puntos. Por eso interesa observar también cuántas referencias siguen entre las tres primeras.

#pagebreak(weak: true)
== Localización de requisitos en la ficha <res-localizacion>

Las doce fichas aportaron 187 secciones y 283 fragmentos al índice. El conjunto incluía siete PDF enlazados directamente desde las fichas. Para cada fragmento documental se conservaron las páginas de procedencia.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Fuente], [Secciones], [Frag. HTML], [Archivos PDF], [Frag. PDF]),
  [ACCIÓ], [58], [57], [7], [112],
  [SPRI], [129], [114], [0], [0],
  [*Total*], [187], [171], [7], [112],
), caption: [Contenido incorporado a PostgreSQL. Se comprobó la presencia de vectores de 768 dimensiones en los resúmenes y fragmentos.])

Para que el extractor pueda leer el requisito, el fragmento que lo contiene debe quedar entre los cuatro primeros de la ficha. La siguiente comparación muestra cómo cambia esa selección al formular la consulta en la lengua del documento.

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

El número de fragmentos ayuda a interpretar esta diferencia. Las fichas en euskera reunían el doble de fragmentos HTML. Al seleccionar siempre cuatro por ficha, el extractor recibía una proporción menor del texto.

El filtro conservó 26 evidencias en tres fichas. En las otras nueve, el sistema carecía de evidencias para evaluar el perfil.

En estos casos, la aplicación conserva la convocatoria en los resultados, indica que la elegibilidad es #link(<orden>)[incierta] y ofrece el enlace a la ficha oficial. El solicitante puede revisar las bases aunque la extracción haya fallado.

#pagebreak(weak: true)
#set par(leading: 0.53em, spacing: 0.73em)
== Selección de documentos <res-fuentes>

La primera comparación partió de una ficha con 2650 unidades de texto. Al buscar requisitos de participación, los 27 primeros resultados procedían de documentos compartidos con otras convocatorias. Ningún fragmento pertenecía a un archivo exclusivo de la ficha.

Para dar más peso a los documentos específicos, se redujo la puntuación de los que aparecían en más fichas. Solo cambiaron cinco de los 27 fragmentos. La frecuencia media de las fuentes seleccionadas pasó de 39,89 a 35,04 fichas y todos los documentos seguían siendo compartidos.

La estrategia jerárquica restringió la búsqueda a los enlaces de las secciones elegidas. En cada una de las tres fichas, esos enlaces conducían a un único documento. Dos fichas remitían al mismo anexo.

#figure(table(
  columns: (1fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Registro], [HTML], [Anexos], [Frag. de anexos], [Vinculados], [Comunes]),
  [5], [23], [13], [2824], [119], [5],
  [117], [28], [14], [2621], [110], [4],
  [118], [25], [16], [2918], [110], [4],
), caption: [Fragmentos disponibles, vinculados a las secciones elegidas y comunes a ambas selecciones de 27 pasajes documentales.])

Cada estrategia seleccionó 93 fragmentos. Ambas compartían los doce fragmentos HTML de partida, pero solo coincidieron en 13 de los 81 fragmentos documentales. En total se procesaron 161 entradas distintas.

Para comprobar si esa diferencia se mantenía después del filtrado, se compararon por parejas los textos de las tres fichas. El índice de Jaccard vale uno cuando ambas listas contienen los mismos textos y cero cuando no comparten ninguno.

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

Cuando las fichas remitían a anexos distintos, la selección global produjo 32 textos comunes entre 41 textos diferentes. Con la selección jerárquica solo se repitieron tres de 116. La sección desde la que se accede al documento ayudó a recuperar información específica de cada convocatoria.

En las dos fichas que remitían al mismo anexo, ambas estrategias devolvieron listas idénticas para las dos convocatorias. Al buscar la misma propiedad en el mismo documento, el sistema volvió a seleccionar los mismos párrafos.

#ejemplo([Dos resultados para una consulta sobre elegibilidad], [
*Selección global.* La página 41 del manual general remite al lector a las bases de la convocatoria.

*Selección jerárquica.* La página 9 del anexo enumera países en los que puede estar establecida la entidad. Este pasaje permite contrastar directamente el requisito con el perfil.
])

En una revisión exploratoria anterior se valoró la utilidad de una muestra de resultados. La selección global produjo cinco enunciados, uno secundario y cuatro irrelevantes. La jerárquica produjo quince, de los que dos ayudaban a valorar la candidatura, siete eran secundarios y seis irrelevantes. Recuperar más información útil también aumentó el volumen de lectura.

== Coste de la agrupación <agrupacion>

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

En la selección global, agrupar los enunciados redujo en siete los textos finales y elevó de 129 a 260 las decisiones del modelo. En la jerárquica, el lector recibió nueve textos menos a cambio de pasar de 200 a 450 decisiones.

Las cuatro variantes reutilizaron resultados intermedios. En conjunto se enviaron 451 peticiones al servicio de decisión y ocho al de representación vectorial.

También se probó a omitir las comparaciones entre enunciados del mismo fragmento. En una muestra de 38 enunciados, el coste estimado sin caché bajó de 60 a 38 decisiones. Dos de las tres fichas conservaron la misma salida. En la tercera quedaron separados dos enunciados que antes se agrupaban.

*Efecto del filtro.* Al elevar la relevancia mínima de 0,50 a 0,80, la selección global pasó de 95 textos a 58 y la jerárquica de 154 a 112. Para valorar el efecto sobre el solicitante también importa qué requisitos se pierden al acortar la lista.

#pagebreak(weak: true)
#set par(leading: 0.63em, spacing: 0.94em)
== Elegibilidad por condición <res-eleg>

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

En uno de los perfiles incompletos, el modelo consideró cumplida la condición con una confianza de 0,95. El perfil acreditaba la actividad y la ubicación de la entidad, pero faltaba confirmar el tipo de proyecto. Una decisión puede recibir una puntuación alta aunque la información solo cubra parte del requisito.

#comparacion((
  ([Cumple], 75, 55.6),
  ([Incumple], 90.9, 80),
  ([Indeterminada], 55.2, 47.8),
  ([No aplicable], 47.6, 0),
), ([Clase más probable], [Umbral de 0,70]), [F1 por clase en porcentaje al aplicar dos reglas a las mismas puntuaciones.])

Al elegir siempre la clase más probable, los aciertos subieron a 32 de 48. A cambio, el sistema reconoció solo ocho de los doce perfiles incompletos. Exigir una confianza mínima permitió detectar tres casos más en los que faltaban datos.

Cuando queda una condición pendiente y ningún incumplimiento confirmado, la convocatoria sigue visible como *preliminarmente elegible*. Si falta un dato del perfil, las #link(<seguimiento>)[preguntas de seguimiento] permiten aportarlo y repetir la evaluación.

#pagebreak(weak: true)
== Ordenación de convocatorias <res-orden>

La búsqueda semántica situó la referencia en primer lugar en los 16 perfiles. Al incorporar la valoración de elegibilidad, trece referencias conservaron la primera posición y tres pasaron a la segunda. La recuperación entre las tres primeras permanece constante y oculta ese cambio de orden.

#figure(table(
  columns: (1fr, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  table.header([Ordenación], [Primera], [Tres primeras], [MRR], [NDCG\@3]),
  [Semántica], [16/16], [16/16], [1,000], [1,000],
  [Híbrida], [13/16], [16/16], [0,906], [0,931],
), caption: [Posición del objetivo con las mismas doce candidatas por perfil.])

En uno de los cambios de orden, dos convocatorias admitían el mismo tipo de entidad. El modelo consideró cumplido el requisito de una y dejó el de la otra pendiente. La ventaja en elegibilidad bastó para situar en primer lugar la opción menos afín al proyecto.

La #link(<res-panel>)[comparación entre las seis fuentes] repite la prueba con otros perfiles.

== Consulta documental <res-consulta>

#figure(table(
  columns: (1fr, auto, auto, auto),
  align: (left, right, right, right),
  table.header([Dato solicitado], [Preguntas], [Con afirmaciones], [Abstenciones]),
  [Presente en el resumen], [16], [15], [1],
  [Ausente del resumen], [8], [1], [7],
  [*Total*], [24], [16], [8],
), caption: [Disponibilidad del dato y respuesta tras la verificación de citas.])

Cuando el resumen contenía el dato solicitado, la aplicación respondió a quince de las dieciséis preguntas. Cuando faltaba, se abstuvo en siete de ocho ocasiones.

Las dieciséis respuestas sumaron 50 afirmaciones. En la única respuesta a una pregunta sin respaldo, el sistema citó el presupuesto de toda la convocatoria y aclaró que desconocía el máximo por proyecto. El recuento la clasifica como respuesta porque contiene una afirmación verificada, aunque la cuantía solicitada quedó sin precisar.

#pagebreak(weak: true)
== Comparación entre las seis fuentes <res-panel>

=== Clasificación y extracción

El clasificador acertó en *28 de 36 textos*. Aceptó doce de las dieciocho convocatorias y dos de los dieciocho controles. Los errores se concentraron en la pérdida de convocatorias válidas. En una fuente se rechazaron todos los textos, lo que explica que sus únicos aciertos correspondan a los controles.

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

*Redundancia.* Los bloques finales contenían 28 apariciones de oraciones anotadas. De ellas, 24 eran pertinentes y cuatro ajenas al requisito. Ninguna se repitió literalmente dentro del mismo caso.

*Extracción de atributos.* El esquema fijo recuperó 16 intervalos de los 43 anotados y añadió 48 sin correspondencia. Su precisión fue del 25,0 % y su F1, del 29,9 %. Con las etiquetas descubiertas se generaron 88 intervalos y ninguno coincidió a la vez en campo y límites con la referencia.

Se repitió el problema de vocabulario observado en la primera prueba. Entre las etiquetas de cierre aparecieron dos expresiones que el evaluador dejaba fuera de las equivalencias admitidas.

*Extracción de requisitos.* Al proporcionar el pasaje correcto, los bloques iniciales contenían las 31 oraciones pertinentes. Tras el filtrado quedaron 24.

Seis de las siete pérdidas se concentraron en una misma fuente. En la prueba de búsqueda dentro de la ficha, los requisitos ya se habían perdido al seleccionar los fragmentos. Al entregar directamente los pasajes correctos, el extractor recuperó las oraciones y el filtro volvió a descartarlas. Son dos momentos distintos en los que puede desaparecer la misma información.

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
), caption: [Aciertos entre 494 candidatas en primera posición y entre las tres primeras. Cada fuente aporta doce búsquedas, cuatro por ficha.])

#comparacion((
  ([Castellano], 16.7, 83.3),
  ([Inglés], 55.6, 77.8),
  ([Catalán], 22.2, 44.4),
  ([Euskera], 11.1, 33.3),
), ([BM25], [EmbeddingGemma]), [Porcentaje de primeros puestos según la lengua de la consulta. Cada fila incluye los mismos 18 objetivos de las seis fuentes.])

La ventaja global de la búsqueda vectorial fue de 33,3 puntos porcentuales. Al remuestrear las fichas dentro de cada fuente 10 000 veces, manteniendo juntas sus cuatro consultas, los percentiles 2,5 y 97,5 fueron 19,4 y 47,2 puntos.

La lengua de publicación influyó en los resultados de las consultas en euskera. Las tres referencias publicadas en esa lengua ocuparon el primer puesto. Entre las quince publicadas en otras lenguas, solo tres lo alcanzaron.

#pagebreak(weak: true)
=== Elegibilidad y consulta <panel-consulta>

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

*Ordenación.* Las doce referencias conservaron el primer puesto al incorporar la elegibilidad. Los perfiles describían proyectos lo bastante específicos para identificarlas por su temática.

*Elegibilidad.* En una fuente, las ocho decisiones quedaron indeterminadas. Solo dos correspondían a perfiles incompletos. En los otros seis casos, el modelo disponía del dato necesario.

*Seguimiento.* De las 387 condiciones del catálogo, 381 tenían al menos una pregunta asociada. Al presentar cada condición como pendiente, la aplicación seleccionó una pregunta vinculada en 381 casos (98,4 %). Las seis restantes carecían de asociación. Al marcar las preguntas como contestadas, ninguna volvió a proponerse.

*Consulta.* Las 47 citas de las catorce respuestas coincidieron con el texto y la dirección de sus resúmenes. De las doce consultas con respaldo, diez obtuvieron el dato correcto. En Startup Capital se describió la finalidad de la ayuda y se omitió el límite de 18 meses. En Renove Smart Industry se atribuyó el 25 % a un concepto distinto de los servicios de consultoría. En dos preguntas sin respaldo se citaron otras condiciones del programa.

#ejemplo([Una cita correcta con el umbral invertido], [
*Fuente.* Las bases de Renove Smart Industry exigían que el presupuesto del proyecto superara los 50 000 euros.

*Respuesta.* El sistema afirmó que se admitían proyectos por debajo de ese importe. El verificador aceptó la afirmación y marcó la respuesta como completa.
])

El #link(<verificacion>)[enlace al pasaje original] permite al lector comprobar el sentido de la desigualdad antes de descartar el proyecto.
