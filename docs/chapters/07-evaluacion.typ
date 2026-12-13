= Diseño de la evaluación

== Preguntas, unidades y controles

La evaluación sigue el orden en que pueden perderse oportunidades o introducirse errores. Para la primera pregunta de investigación se comprueba la interacción del navegador con páginas controladas y la capacidad del clasificador para reconocer una oportunidad. Para la segunda se comparan las salidas de extracción antes y después del filtrado y se estudia el efecto de restringir las fuentes documentales. Para la tercera se examinan las decisiones de elegibilidad y las respuestas a preguntas con y sin respaldo.

#figure(table(
  columns: (1.25fr, 1.65fr, 1.25fr),
  table.header([Bloque], [Material], [Unidad observada]),
  [Navegación], [Páginas locales de consentimiento, convocatorias y referencias], [Acción o colección],
  [Clasificación], [32 textos equilibrados por idioma y clase], [Oportunidad individual],
  [Metadatos], [20 ejemplos de desarrollo y 24 resúmenes de prueba], [Campo e intervalo],
  [Evidencias], [24 casos, 6 sin respuesta], [Oración y hecho],
  [Recuperación], [16 pasajes con 2 consultas por pasaje], [Posición del objetivo],
  [Documentación europea], [Trazas de los registros 5, 117 y 118], [Fragmento y grupo],
  [Aplicación], [12 pruebas controladas, 16 decisiones y 8 consultas con modelos], [Estado y respuesta],
), caption: [Material de evaluación y unidad de análisis en cada tarea.])

Las páginas locales fijan los elementos que deberían reconocerse. El banco bilingüe contiene textos ficticios anotados en español e inglés. La documentación europea se estudia mediante trazas que conservan las entradas seleccionadas y las decisiones del procesamiento. Para la aplicación se añadieron casos independientes que permiten controlar la información disponible en el perfil y en la fuente.

Los identificadores del banco son locales a cada tarea. El ejemplo `es05` de extracción y el `es05` de recuperación pertenecen a colecciones diferentes. Por ese motivo se indica siempre la tarea al analizar ejemplos particulares.

#pagebreak(weak: true)
== Anotación y métricas de extracción

En clasificación se considera positivo un texto que describe una oportunidad individual de participación. Para los metadatos, un acierto requiere identificar el campo y los dos extremos del intervalo en caracteres Unicode. Los nombres de campos en ambos idiomas se corresponden mediante un repertorio de equivalencias aplicado durante la puntuación. Un intervalo incorrecto añade a la vez un falso positivo y un falso negativo.

En las evidencias se distinguen oraciones y hechos. Las anotaciones indican qué oraciones constituyen formas intercambiables de un mismo hecho. En el caso `es01`, las dos expresiones que restringen la ayuda a pymes pertenecen a un grupo y la exigencia de una oficina en la comarca forma otro. Si se recuperan las tres frases, se aciertan las tres oraciones y se recuperan los dos hechos con una mención sobrante. Con una frase de cada grupo se conserva la información necesaria y desaparece el exceso.

Las predicciones y referencias se emparejan una a una dentro de cada caso. Se suman los verdaderos positivos (VP), falsos positivos (FP) y falsos negativos (FN) antes de calcular la precisión $P$, la exhaustividad $R$ y la medida $F_1$. Se trata, por tanto, de una microagregación.

$ P = "VP"/("VP"+"FP"), quad R = "VP"/("VP"+"FN"), quad
F_1 = (2 "VP")/(2 "VP"+"FP"+"FN"). $

Cuando el denominador es cero, el evaluador asigna cero a la métrica. La coincidencia exacta por caso tiene en cuenta también las respuestas vacías correctas. En clasificación equivale a la exactitud. Para los hechos finales se puntúa el texto del representante que llega a la aplicación. Esta decisión hace visible una pérdida de información si un enunciado necesario queda oculto tras otro más general.

== Recuperación bilingüe

Cada pasaje del banco tiene una consulta en inglés y otra en español. Se calcula la similitud con los dieciséis textos y se identifica la posición $r_i$ del único pasaje anotado para la consulta $i$. Los empates se resuelven por orden de entrada. La recuperación en las primeras $k$ posiciones es la proporción de consultas con $r_i <= k$. El rango recíproco medio (MRR) otorga más valor a los primeros lugares.

$ "MRR" = 1/n sum_(i=1)^n 1/r_i. $

Se examinan las cuatro direcciones lingüísticas. Como referencia léxica se calcula BM25 con $k_1=1.2$ y $b=0.75$, sin traducción ni lematización. Se normalizan mayúsculas y se cuentan palabras completas, incluidas las funcionales. Para un término presente en $f$ de $N$ pasajes se usa el peso $ln(1+(N-f+0.5)/(f+0.5))$.

#pagebreak(weak: true)
== Comparación de estrategias documentales

El experimento ampliado utiliza la propiedad «Eligibility criteria». Para cada registro se ordenan por similitud los fragmentos HTML y los documentales. Se fijan cuatro fragmentos HTML comunes a las dos estrategias y se reservan otras veintisiete posiciones para documentos. Se excluye el resumen en ambas variantes con el fin de mantener constante la comparación.

En la estrategia *global* pueden competir todos los fragmentos de documentos de la ficha. En la estrategia *jerárquica* solo se admiten documentos enlazados desde las secciones de los cuatro fragmentos HTML seleccionados. Si faltasen candidatos, la segunda estrategia dejaría las posiciones libres. En los tres registros de la traza se completaron las veintisiete posiciones.

Se procesa la unión de las selecciones, reutilizando extracciones idénticas. Cada estrategia se ejecuta con agrupación y sin ella. En ambas se aplica el filtro de relevancia. Se cuentan enunciados de entrada, fusiones, decisiones de comparación y de relevancia, y grupos finales. Las peticiones HTTP se registran aparte porque varias decisiones pueden aprovechar una respuesta previa.

Para estudiar la especificidad se comparan también los textos de dos registros. Sean $X$ e $Y$ los conjuntos de cadenas literales de sus entradas o de sus representantes finales. El índice de Jaccard mide la fracción de textos compartidos respecto de la unión.

$ J(X,Y) = (abs(X inter Y)) / (abs(X union Y)). $

Este cálculo exige igualdad de las cadenas completas. Dos pasajes que mencionan la misma regla con palabras distintas siguen contando como textos diferentes. Los identificadores de base de datos se utilizan para seleccionar los registros, y se prescinde de ellos al comparar los textos.

#pagebreak(weak: true)
== Pruebas y piloto de la aplicación

Se diseñaron cinco pruebas de agregación y ordenación y siete de verificación documental. Los servicios externos se sustituyen por respuestas controladas para comprobar, entre otros casos, el umbral exacto, la ausencia de requisitos, una cita que difiere en una mayúscula y el rechazo conjunto de una respuesta parcialmente válida. Las pruebas utilizan las funciones de la aplicación y sus parámetros de configuración.

El piloto complementa estas comprobaciones con inferencia local. Para evaluar elegibilidad se definieron cuatro escenarios, dos por idioma, sobre el tipo de entidad o la duración máxima del proyecto. Cada escenario incluye un cumplimiento explícito, una incompatibilidad, una descripción incompleta y un enunciado administrativo ajeno a la elegibilidad. Los dieciséis casos reparten por igual los cuatro estados esperados.

En la consulta documental se fijó un único pasaje por pregunta para aislar la generación y la verificación. Cuatro preguntas admitían una respuesta literal sobre el plazo o el tipo de entidad. Las otras cuatro pedían un presupuesto ausente o la cobertura de una partida distinta de la citada. Se conservaron la generación intermedia y la salida posterior a los controles. La revisión contrasta el dato solicitado, la cita y la presencia de una respuesta final.

== Versiones y condiciones de ejecución

El banco bilingüe corresponde a la revisión `c5b8ebc` de Crawlstr. La ejecución registrada utilizó CPU, seis hilos y una instancia de inferencia del motor llama.cpp incluido en Ollama, mediante un transporte local. D1 2B recurrió a decisiones por oración. La generación de campos reutilizó las veinte respuestas de desarrollo de LFM3. Las tablas se recalcularon a partir de las predicciones conservadas.

El análisis del código toma como referencia las revisiones `f3cd7dd` de Crawlstr y `c6c51c8` de Funding Agent, junto a la configuración local. La validación ampliada registra los modelos `d1:extraction` y `embeddinggemma`. El piloto emplea los identificadores de Funding Agent indicados en el capítulo 3. Esta separación permite situar los cambios posteriores al banco inicial, en especial el ajuste de lotes y la omisión de comparaciones internas a un fragmento.
