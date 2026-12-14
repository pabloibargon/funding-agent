= Diseño de la evaluación

== Preguntas, unidades y controles

La evaluación sigue el orden en que pueden perderse oportunidades o introducirse errores. Para la primera pregunta de investigación se comprueba la interacción del navegador con páginas controladas y la capacidad del clasificador para reconocer una oportunidad. Para la segunda se comparan las salidas de extracción antes y después del filtrado y se estudia el efecto de restringir las fuentes documentales. Para la tercera se examinan las decisiones de elegibilidad y las respuestas a preguntas con y sin respaldo.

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
  [Documentación europea], [Trazas históricas de los registros 5, 117 y 118], [Fragmento y grupo],
), caption: [Material de los ensayos iniciales y unidad de análisis en cada tarea.])

El autor revisó las anotaciones del banco inicial. La recuperación bilingüe incluye doce objetivos de la BDNS, nueve de UKRI y tres de Wellcome, con una consulta en español y otra en inglés por registro. La prueba multilingüe conserva esas consultas y añade otras 48. Las trazas europeas se presentan por separado.

Las consultas comparten registros y cada perfil tiene un solo objetivo anotado. Otras oportunidades también podrían resultar pertinentes. En el banco inicial, la consulta se limita al resumen elegido.

#pagebreak(weak: true)
== Anotación y métricas de extracción

En clasificación se considera positivo un texto que describe una oportunidad individual de participación. Para los metadatos, un acierto requiere identificar el campo y los dos extremos del intervalo en caracteres Unicode. Los nombres de campos en ambos idiomas se corresponden mediante un repertorio de equivalencias aplicado durante la puntuación. Un intervalo incorrecto añade a la vez un falso positivo y un falso negativo.

En las evidencias se distinguen oraciones y hechos. Las anotaciones indican qué oraciones constituyen formas intercambiables de un mismo hecho. Por ejemplo, la ficha de Wellcome Accelerator Awards exige que la entidad administradora esté en el Reino Unido y añade que la ayuda no puede mantenerse en una institución de otro país. Ambas oraciones representan un mismo hecho. La residencia o el lugar de trabajo de la persona solicitante constituye otro requisito y se puntúa por separado.

Las predicciones y referencias se emparejan una a una dentro de cada caso. Se suman los verdaderos positivos (VP), falsos positivos (FP) y falsos negativos (FN) antes de calcular la precisión $P$, la exhaustividad $R$ y la medida $F_1$. Se trata, por tanto, de una microagregación.

$ P = "VP"/("VP"+"FP"), quad R = "VP"/("VP"+"FN"), quad
F_1 = (2 "VP")/(2 "VP"+"FP"+"FN"). $

Cuando el denominador es cero, el evaluador asigna cero a la métrica. La coincidencia exacta por caso tiene en cuenta también las respuestas vacías correctas. En clasificación equivale a la exactitud. En los hechos finales se puntúa el representante que llega a la aplicación.

== Recuperación bilingüe

Cada resumen del banco tiene una consulta en inglés y otra en español. Se calcula la similitud con los veinticuatro textos y se identifica la posición $r_i$ del único pasaje anotado para la consulta $i$. Los empates se resuelven por orden de entrada. La recuperación en las primeras $k$ posiciones es la proporción de consultas con $r_i <= k$. El rango recíproco medio (MRR) otorga más valor a los primeros lugares.

$ "MRR" = 1/n sum_(i=1)^n 1/r_i. $

Se examinan las cuatro direcciones lingüísticas. Como referencia léxica se calcula BM25 con $k_1=1.2$ y $b=0.75$, sin traducción ni lematización. Se normalizan mayúsculas y se cuentan palabras completas, incluidas las funcionales. Para un término presente en $f$ de $N$ pasajes se usa el peso $ln(1+(N-f+0.5)/(f+0.5))$.

Se remuestrean los registros con reemplazo 10 000 veces por fuente, manteniendo juntas las dos consultas y las posiciones de ambos métodos en el catálogo original. Se informan los percentiles 2,5 y 97,5 de la diferencia de aciertos en primera posición.

#pagebreak(weak: true)
== Evaluación multilingüe

La segunda prueba utiliza los 494 resúmenes del catálogo. Se conservan las 48 consultas anteriores para aislar el efecto del tamaño y la composición del catálogo. Se añaden otras 48 sobre doce fichas de dos portales autonómicos.

#figure(table(
 columns: (1fr, 1fr, 1fr),
 table.header([Fuente], [Lengua de la ficha], [Consultas]),
 [ACCIÓ @accio], [Catalán], [6 fichas × 4 lenguas],
 [SPRI @spri], [Euskera], [6 fichas × 4 lenguas],
), caption: [Ampliación del banco con consultas en catalán, euskera, castellano e inglés.])

Cada consulta expresa una necesidad concreta en las cuatro lenguas. Por ejemplo, se busca apoyo para sustituir maquinaria antigua por equipos industriales avanzados. Las cuatro formulaciones comparten como referencia el programa Renove Smart Industry. Se registra la posición de esa ficha entre las 494 candidatas. Las consultas se redactaron para el ensayo y el índice conserva el idioma de publicación.

*Incorporación al catálogo.* Se seleccionaron las direcciones de las fichas y se procesó el contenido principal de cada página con Crawlstr. El resumen combina el título y los dos primeros párrafos de más de 85 caracteres. Se guardan las secciones, los anexos enlazados directamente, los fragmentos y sus vectores. A continuación se descubren atributos y se extraen condiciones. Este ensayo comienza en la ficha y deja fuera la localización automática del listado.

*Control del índice.* Al volver a codificar los mismos textos, los 304 resúmenes de la BDNS presentaron una similitud coseno inferior a 0,09 respecto de sus vectores almacenados. La dimensión coincidía, pero las representaciones diferían. Se regeneraron en memoria todos los vectores con la misma versión de EmbeddingGemma. Los resultados corresponden a este índice experimental. El índice persistente conservó sus vectores originales. Se utilizó el mismo catálogo para BM25 y se resolvieron los empates por identificador ascendente.

*Selección dentro de la ficha.* Se señaló un fragmento HTML por programa con un requisito de participación o del proyecto. Se comprobó si figuraba entre los cuatro primeros al buscar con la etiqueta inglesa de producción y al formular la consulta en la lengua del portal. Este diagnóstico exploratorio distingue el acceso a la fuente de la extracción posterior de su contenido.

#pagebreak(weak: true)
== Comparación de estrategias documentales

El experimento ampliado utiliza la propiedad «Eligibility criteria». Para cada registro se ordenan por similitud los fragmentos HTML y los documentales. Se fijan cuatro fragmentos HTML comunes a las dos estrategias y se reservan otras veintisiete posiciones para documentos. Se excluye el resumen en ambas variantes con el fin de mantener constante la comparación.

En la estrategia *global* pueden competir todos los fragmentos de documentos de la ficha. En la estrategia *jerárquica* solo se admiten documentos enlazados desde las secciones de los cuatro fragmentos HTML seleccionados. Si faltasen candidatos, la segunda estrategia dejaría las posiciones libres. En los tres registros de la traza se completaron las veintisiete posiciones.

Se procesa la unión de las selecciones, reutilizando extracciones idénticas. Cada estrategia se ejecuta con agrupación y sin ella. En ambas se aplica el filtro de relevancia. Se cuentan enunciados de entrada, fusiones, decisiones de comparación y de relevancia, y grupos finales. Las peticiones HTTP se registran aparte porque varias decisiones pueden aprovechar una respuesta previa.

Para estudiar la especificidad se comparan también los textos de dos registros. Sean $X$ e $Y$ los conjuntos de cadenas literales de sus entradas o de sus representantes finales. El índice de Jaccard mide la fracción de textos compartidos respecto de la unión.

$ J(X,Y) = (abs(X inter Y)) / (abs(X union Y)). $

Este cálculo exige igualdad de las cadenas completas. Dos pasajes que mencionan la misma regla con palabras distintas siguen contando como textos diferentes. Los identificadores de base de datos se utilizan para seleccionar los registros, y se prescinde de ellos al comparar los textos.

#pagebreak(weak: true)
== Evaluación de la aplicación

*Decisiones por condición.* Para cada uno de los doce resúmenes británicos se plantea un requisito con tres perfiles. Uno lo cumple, otro lo contradice y el tercero omite información necesaria. Una cuarta prueba utiliza un dato administrativo, como la fecha de publicación, para comprobar si se reconoce como no aplicable. Cada clase reúne doce casos. Con un umbral de 0,70, una decisión de baja confianza se registra como indeterminada. Se evalúa la condición individual antes de calcular el estado global de la convocatoria.

*Ordenación.* Se compara la posición de una misma referencia para dieciséis perfiles ante las doce candidatas. La primera ordenación usa solo la similitud vectorial. La segunda combina esa señal (75 %) con la evaluación de un requisito seleccionado por convocatoria (25 %). Se incluyen convocatorias de temática cercana, como las dos líneas de astronomía que distinguen entre el sistema solar y el espacio exterior. Se mide el acierto en las posiciones 1 y 3, el MRR y la ganancia descontada normalizada hasta la tercera posición (NDCG\@3). Con un único objetivo, esta última vale $1/log_2(1+r_i)$ si aparece entre los tres primeros y cero en otro caso.

*Consulta.* De las veinticuatro preguntas, dieciséis tienen respuesta en el resumen y ocho solicitan un dato ausente. Se considera abstención toda salida sin afirmaciones verificadas. Se separan las abstenciones en ambos conjuntos para distinguir la pérdida de respuestas útiles de la cautela ante información ausente. La unidad de medida es la respuesta completa.

== Versiones y condiciones de ejecución

Las pruebas de componentes utilizan los bancos congelados en los directorios `crawlstr/benchmark/data` y `funding-agent/benchmark/data`. Crawlstr emplea D1 2B para las decisiones, EmbeddingGemma para las representaciones vectoriales, LFM3 para descubrir etiquetas y GLiNER2.5 multilingüe para extraer campos. Funding Agent utiliza los modelos de decisión, representación y generación indicados en su configuración. Los informes y las predicciones permiten reproducir los cálculos y examinar errores individuales.

#pagebreak(weak: true)
== Comparación entre las seis fuentes

Los ensayos anteriores reúnen más ejemplos de unos portales que de otros. Para comprobar si una misma tarea funciona en todas las fuentes, se preparó una segunda muestra en la que *cada portal aporta el mismo número de casos*. Incluye la BDNS en castellano, UKRI, Wellcome y el portal europeo Funding & Tenders en inglés, ACCIÓ en catalán y SPRI en euskera. Se reutilizan algunos ejemplos del banco inicial y se presentan los resultados por separado.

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

*Qué se mantiene constante.* Se compara la misma necesidad en cuatro lenguas, primero entre los 18 resúmenes seleccionados y después en el catálogo de 494. Para extraer evidencias se entrega el pasaje señalado y se conserva la etiqueta inglesa de producción. Así se puede estudiar la extracción incluso si la búsqueda dentro de la ficha había omitido el requisito.

*Qué información recibe la aplicación.* Cuando el resumen no recoge el requisito, se añade un extracto literal de la página de detalle. La condición, el perfil y las preguntas se presentan en la lengua del portal. Por cada ficha se comprueba el cumplimiento, el incumplimiento, la falta de información y el reconocimiento de un texto que no impone un requisito.

En Renove Smart Industry, por ejemplo, la asesoría no puede superar el 25 % del presupuesto. Para un proyecto de 80 000 euros se compara un perfil que declara el 25 % con otro que declara el 40 %. Un tercero omite el porcentaje. El primero permite comprobar si el sistema interpreta correctamente el límite inclusivo.
