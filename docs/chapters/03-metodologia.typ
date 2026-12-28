#set table(inset: (x: 4pt, y: 3pt))
#set list(spacing: 0.36em)
#set enum(spacing: 0.36em)
#show figure: set block(above: 0.85em, below: 0.85em)
#set par(leading: 0.5em, spacing: 0.68em)
#import "../assets/figuras.typ": diagrama
= Metodología y arquitectura <metodo>

El catálogo permite separar el ritmo de publicación de los portales del ritmo de consulta de los solicitantes. Mientras el rastreo lo actualiza cuando cambian las publicaciones, la aplicación lo consulta cada vez que una entidad describe su proyecto.

== Estrategia de investigación

Siguiendo la estrategia de diseño y creación de Oates @oates2006, cada iteración parte de un problema observado al utilizar el prototipo. Por ejemplo, cuando la búsqueda por similitud devuelve sobre todo anexos comunes a muchas ayudas, se modifica la forma de seleccionar las fuentes y se comparan los resultados sobre las mismas fichas.

Para contrastar la #link(<preguntas>)[hipótesis] se examinan por separado la identificación de convocatorias, su ordenación según el proyecto y los requisitos, y el respaldo documental de las respuestas. Se utilizan tres tipos de evidencia.

- Las *pruebas funcionales* verifican el comportamiento del programa con entradas conocidas.
- Los *ejemplos anotados* permiten medir los aciertos y errores en varias lenguas.
- Las *trazas de ejecución* muestran qué documentos se seleccionaron y qué decisiones se tomaron al procesar anexos extensos.

== Planificación y evolución de la propuesta <plan>

La @horas detalla la dedicación prevista para cada actividad del cronograma de la @cronograma.

#figure(table(
  columns: (1.3fr, auto, auto, 1.65fr),
  align: (left, center, right, left),
  table.header([Actividad], [Semanas], [Horas], [Producto asociado]),
  [Definición], [1–2], [20], [Propuesta y objetivos],
  [Revisión], [2–5], [45], [Estado del arte],
  [Rastreo], [5–8], [50], [Agentes y pruebas web],
  [Procesamiento], [8–10], [45], [Esquema y evidencias],
  [Recomendación], [10–12], [35], [Perfil y cuestionario],
  [Consulta], [11–13], [40], [Respuestas con citas],
  [Evaluación], [13–14], [25], [Predicciones y trazas],
  [Documentación], [13–16], [40], [Memoria y anexo],
  [*Total previsto*], [*1–16*], [*300*], [*12 créditos ECTS*],
), caption: [Distribución de horas estimada en la planificación inicial.]) <horas>

Aunque el plan inicial preveía adaptadores para el portal europeo, el CDTI y SPRI, se optó por que Crawlstr descubriera y guardara el recorrido de cada fuente a partir de una definición de convocatoria y sus exclusiones. El CAPTCHA impidió incorporar el CDTI, mientras que en ACCIÓ y SPRI se pudo trabajar a partir de las direcciones de las fichas.

Para que una misma respuesta pudiera resolver dudas comunes a varias ayudas, se sustituyó el formulario de campos fijos por un #link(<cuestionario>)[cuestionario generado a partir de las condiciones]. Los pesos que se iban a ajustar en el formulario se fijan en la configuración.

=== Coste del prototipo

Los ensayos se ejecutaron con el equipo disponible y servicios locales, sin tarifas por petición. El coste de una implantación dependería de la dedicación del personal, el almacenamiento y la electricidad necesaria para construir y actualizar el índice.

== Arquitectura de los componentes

La @arquitectura muestra cómo se reparten las tareas entre los dos componentes.

- *Crawlstr* se plantea como un motor genérico de rastreo y extracción. Recibe una definición de los registros y de las propiedades que se buscan, localiza colecciones y construye un catálogo con las fuentes y evidencias encontradas. Su funcionamiento no depende de que los registros sean convocatorias.
- *Funding Agent* utiliza ese catálogo y añade una capa orientada a la financiación. Interpreta las condiciones de las convocatorias, genera preguntas para completar el perfil del solicitante y proporciona la interfaz de búsqueda y consulta.

Ambos comparten los servicios de inferencia y la base de datos. El catálogo se prepara antes de la sesión.

#figure(image("../assets/arquitectura.svg", width: 82%), caption: [Arquitectura de Crawlstr y Funding Agent, servicios de inferencia y almacenamiento compartido.]) <arquitectura>

El #link(<datos>)[esquema de datos] vincula los registros de Crawlstr con las preguntas de Funding Agent.

== Tecnologías utilizadas

- *Python* es el lenguaje de implementación de Crawlstr y Funding Agent y permite integrar los clientes, los modelos y el procesamiento documental.
- *Playwright y Chromium* permiten controlar el navegador, observar las páginas y ejecutar las acciones necesarias para recorrer los listados y acceder a las fichas.
- *PostgreSQL y pgvector* almacenan registros, documentos, metadatos y vectores. La extensión permite comparar representaciones vectoriales dentro de la base de datos.
- *Ollama* sirve los modelos locales. Los clientes también admiten servicios con una API compatible.
- *Streamlit* proporciona la interfaz de la aplicación para introducir el perfil, revisar recomendaciones y consultar convocatorias.

=== Modelos

La @modelos identifica el modelo que se utiliza en cada una de las cuatro operaciones del sistema. Mientras el cliente de decisión elige entre alternativas y el generador produce texto estructurado, el codificador representa los textos como vectores y el extractor localiza valores en el resumen.

#figure(table(
  columns: (1.5fr, 0.62fr, 2.45fr),
  table.header([Modelo y tarjeta], [Parámetros], [Uso en el proyecto]),
  [#link("https://huggingface.co/LiquidAI/d1-2B")[Liquid AI d1-2B]], [1,92 mil millones], [Decisiones de navegación, detección y relevancia de evidencias, evaluación de condiciones y citas.],
  [#link("https://huggingface.co/LiquidAI/LFM3-1.7B")[Liquid AI LFM3-1.7B]], [1,73 mil millones], [Generación de etiquetas para el esquema de Crawlstr y respuestas de consulta documental.],
  [#link("https://huggingface.co/Qwen/Qwen3.5-4B")[Qwen3.5-4B]], [4 mil millones], [Generación y consolidación de preguntas para el cuestionario.],
  [#link("https://huggingface.co/google/embeddinggemma-300m")[EmbeddingGemma 300M]], [300 millones], [Representación de resúmenes, fragmentos, preguntas y registros para recuperación y comparación.],
  [#link("https://huggingface.co/fastino/gliner2.5-multi-v1")[GLiNER2.5 multi v1]], [287 millones], [Extracción multilingüe de campos y posiciones en los resúmenes.],
), caption: [Modelos de la configuración local, número de parámetros indicado por sus autores y funciones en el prototipo.]) <modelos>

=== Modelos de decisión

Un *modelo de decisión* recibe una descripción del estado actual, una pregunta y las alternativas disponibles. Asigna una probabilidad a cada opción según el criterio indicado en la pregunta. Las alternativas pueden cambiar en cada consulta, de modo que el mismo modelo puede elegir entre dos botones en un portal y entre varios grupos de enlaces en otro. Este enfoque ganó visibilidad en 2026 con la aparición de Jev, de TypeSafe AI, y la incorporación de una interfaz específica para modelos de decisión en Hugging Face @decision2026.

Para navegar, Crawlstr utiliza *d1-2B*, que calcula las probabilidades de todas las opciones en una sola pasada por la red @liquidd1. Al elegir directamente entre los controles disponibles se ahorra el tiempo que un modelo generativo dedicaría a redactar una instrucción token a token. Ese ahorro se acumula cuando el agente trabaja en CPU y encadena varias decisiones antes de llegar al listado.

Crawlstr reduce además el número de consultas al modelo en dos momentos del rastreo.

- *Durante la exploración*, el código agrupa los elementos que comparten estructura. El modelo elige el grupo que corresponde a las convocatorias y el navegador extrae todos sus miembros con un mismo localizador. Una sola elección sirve así para el conjunto de tarjetas.
- *En las actualizaciones*, el navegador #link(<reutilizar>)[reutiliza el recorrido] que el agente ya ha validado. Mientras se mantenga la estructura del portal, puede recuperar nuevas convocatorias sin volver a consultar al modelo para decidir cómo llegar a ellas.
