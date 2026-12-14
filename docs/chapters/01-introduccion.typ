#import "../assets/figuras.typ": diagrama
= Introducción

Una cooperativa que quiere ensayar un sistema de riego puede encontrar dos ayudas casi idénticas al buscar «ahorro de agua». Una financia la compra de sensores por parte de explotaciones agrarias. La otra cubre proyectos de investigación en los que una universidad debe coordinar el consorcio. La primera pregunta de la cooperativa será probablemente si su proyecto encaja en alguna de ellas. Para responder hace falta saber qué quiere hacer, en calidad de qué participaría y qué gastos pretende cubrir.

El ejemplo ilustra una dificultad de la vigilancia de ayudas a la investigación, el desarrollo y la innovación (I+D+i). El vocabulario que permite localizar una convocatoria suele describir el problema que se pretende resolver. Las condiciones que determinan la participación aparecen en apartados distintos y, a menudo, en otros documentos. A la tarea de identificar oportunidades se suma la de reconstruir qué disposiciones se aplican a cada una.

== Contexto y motivación

Para una entidad que estudia varias líneas de financiación, la lectura empieza en un listado. Se descartan resultados, se abren fichas y se consultan bases o programas de trabajo. Parte de ese esfuerzo se repite en cada búsqueda. Un mismo documento puede acompañar a numerosas convocatorias y una misma característica de la entidad, como su lugar de establecimiento, puede resolver varias dudas.

El coste más difícil de percibir es el de una *oportunidad descartada antes de abrir la ficha*. Si un sistema confunde una nueva convocatoria con la resolución de una edición anterior, las fases posteriores ya no tendrán ocasión de corregir el error. En cambio, cuando falta un dato de la entidad, todavía es posible preguntárselo. Esta asimetría explica por qué el trabajo presta especial atención al momento en que se toma cada decisión y a la posibilidad de revisarla.

Otra motivación es el *coste de ejecutar soluciones basadas en modelos de lenguaje*. El uso de modelos de gran tamaño, especialmente al procesar muchas páginas y documentos, puede requerir recursos de cómputo y servicios costosos. Incluso con modelos más pequeños, una GPU puede ser necesaria para obtener tiempos de respuesta adecuados según la tarea y la carga. Por ello, una de las líneas de diseño ha sido buscar una solución que pueda ejecutarse de manera razonable en CPU, mediante modelos pequeños y una distribución del trabajo que limite las llamadas de inferencia. La eficiencia y el coste han guiado estas decisiones desde el desarrollo, aunque su rendimiento práctico depende del hardware, los modelos y el volumen de documentos y requiere mediciones específicas.

La unidad de trabajo elegida es la oportunidad individual de solicitar financiación. Su representación reúne la información publicada en el listado, la ficha de detalle y los documentos que esta enlaza. El solicitante aporta una descripción de su actividad y puede completar datos a medida que examina los resultados. El punto de llegada es una lista razonada de oportunidades que merece la pena estudiar y un medio para consultar su documentación.

== Objetivos y preguntas de investigación

=== Objetivo general y objetivos específicos

El objetivo general es diseñar, implementar y evaluar un sistema multiagente que permita pasar de la exploración de un portal de financiación a la consulta de una convocatoria concreta, conservando el fundamento documental de las decisiones intermedias.

El objetivo se descompone en cinco tareas que pueden evaluarse por separado.

+ *Localizar* listados a partir de una definición de convocatoria y convertir la selección del navegador en una operación repetible.
+ *Representar* fichas y anexos de forma común, conservando su estructura y el origen de cada fragmento.
+ *Extraer* campos y condiciones de participación, midiendo tanto las omisiones como la información redundante que llega al usuario.
+ *Ordenar* oportunidades según el proyecto y las condiciones conocidas, y determinar qué preguntas conviene formular para aclarar los casos pendientes.
+ *Responder* a consultas sobre una oportunidad mediante afirmaciones breves acompañadas de citas verificables.

=== Hipótesis y preguntas de investigación

La hipótesis del trabajo es que un sistema multiagente que combine rastreo modular, síntesis mediante procesamiento de lenguaje natural, emparejamiento multicriterio y consulta RAG anclada a fuentes oficiales puede reducir el tiempo de análisis y mejorar la identificación de ayudas idóneas frente al proceso manual. La evaluación de esta memoria estudia componentes y mecanismos relacionados con esa hipótesis; no incluye una comparación con usuarios frente a un proceso manual y, por tanto, no permite confirmarla en esos términos.

El trabajo se articula en torno a tres preguntas de investigación:

*PI1.* ¿Cómo diseñar una arquitectura modular de crawling capaz de adaptarse de forma desacoplada y resiliente a cambios estructurales en portales heterogéneos?#footnote[El portal de CDTI se mencionaba en la propuesta inicial, pero no se ha trabajado con él porque utiliza un CAPTCHA.]

*PI2.* ¿Qué estrategias de fragmentación semántica e indexación vectorial permiten extraer de manera fiable los criterios de elegibilidad desde anexos y PDFs normativos extensos?

*PI3.* ¿En qué medida una interfaz conversacional garantista basada en RAG con trazabilidad documental estricta previene las alucinaciones en consultas regulatorias complejas?

Para abordarlas se estudian, respectivamente, el reconocimiento y la reproducción de colecciones; la fragmentación, la selección de fuentes y el tratamiento de evidencias; y la respuesta a consultas con y sin respaldo. Estas observaciones concretan partes de las preguntas, pero no equivalen a demostrar resiliencia ante cualquier rediseño, fiabilidad general en documentos normativos ni ausencia de alucinaciones.

== Impacto en sostenibilidad, ética y diversidad

*Sostenibilidad.* El mayor volumen de trabajo se concentra en la lectura inicial de las fichas y sus anexos. Un modelo compacto de representación permite indexar cada fragmento una vez y reutilizar el vector en búsquedas posteriores. Para las decisiones con alternativas conocidas se emplea un modelo pequeño especializado. La generación de texto se reserva para tareas como proponer campos, formular preguntas y redactar respuestas. Se pretende limitar el coste de inferencia en CPU. Para comprobar el ahorro energético habría que medir el consumo por ficha y por consulta, incluido el coste de preparar el índice.

*Responsabilidad ante las fuentes y los solicitantes.* Una consulta automatizada puede imponer carga a un servicio público. Antes de acceder a cada origen, Crawlstr consulta las reglas de exclusión de `robots.txt` @robots. El navegador espacia las acciones que cambian la página y limita el número de pasos. Una vez almacenada la documentación, las consultas del usuario se resuelven sobre la copia local. Para el solicitante, el riesgo principal es descartar una ayuda por falta de datos. El sistema distingue una incompatibilidad de un requisito pendiente y permite revisar el texto que fundamenta la valoración.

*Diversidad lingüística.* Una empresa puede describir su proyecto en euskera y encontrar una ayuda publicada en catalán. La búsqueda literal pierde utilidad cuando la consulta y la ficha comparten pocas palabras. Para comparar textos en distintos idiomas se utiliza un modelo multilingüe, EmbeddingGemma @embeddinggemma. La evaluación conserva la lengua original de la convocatoria y cambia la de la consulta. Así se puede estudiar la visibilidad de una misma oportunidad sin traducir las bases ni alterar las citas.

== Enfoque y método

El proyecto combina desarrollo de software y evaluación experimental. Un conector específico para cada portal permite controlar qué partes de la página se leen, pero exige mantener cada integración. El prototipo explora una alternativa en la que un agente identifica la colección y el navegador verifica un localizador reutilizable. Para distinguir los errores de navegación de los de interpretación también se procesan fichas de dirección conocida. Los ensayos conservan las entradas y las decisiones intermedias de cada etapa.

#pagebreak(weak: true)
== Planificación

La propuesta distribuyó 300 horas en dieciséis semanas. La revisión de antecedentes acompaña al comienzo del desarrollo. El primer hito es obtener un catálogo consultable. Después se incorporan la evaluación del perfil y la consulta de documentos. Las últimas cuatro semanas reúnen la evaluación y la redacción.

#diagrama("planificacion", [Cronograma previsto por semanas. El tramo central corresponde al desarrollo del prototipo.])

Los recursos principales son un equipo con CPU, un navegador automatizado, una base de datos vectorial y un servicio de inferencia local. El capítulo 3 desglosa las horas y los cambios de alcance.

== Productos obtenidos

- *Crawlstr* incorpora al catálogo los resúmenes, secciones y documentos de las convocatorias junto con sus vectores y evidencias.
- *Funding Agent* genera un cuestionario a partir de las condiciones, ordena las oportunidades y ofrece una consulta con citas.
- *Material de evaluación.* Los bancos anotados, las predicciones y los programas de análisis permiten reconstruir las comparaciones de la memoria.

== Organización de la memoria

El capítulo 2 revisa los antecedentes y el 3 explica el diseño. Los capítulos 4 y 5 siguen el recorrido desde el portal hasta las evidencias. Los capítulos 6 y 7 presentan la recomendación y la interfaz. Los capítulos 8 y 9 describen la evaluación y sus resultados. Los capítulos 10 y 11 discuten las limitaciones, el cumplimiento de los objetivos y el trabajo futuro. El anexo recoge las instrucciones de reproducción.
