#import "../assets/figuras.typ": diagrama
= Metodología y arquitectura

Este capítulo presenta la estrategia de trabajo y la organización del prototipo. Describe la planificación, la separación entre el extractor y la aplicación de financiación, y las tecnologías y modelos que permiten ejecutar sus distintas etapas.

== Estrategia de investigación

El trabajo sigue la estrategia de diseño y creación descrita por Oates @oates2006. La construcción del prototipo permite someter decisiones de diseño a prueba con entradas comparables. El ciclo comienza al identificar un problema observable, por ejemplo, que una búsqueda por similitud devuelve principalmente anexos comunes a muchas ayudas. A continuación se modifica una decisión, se conservan las entradas necesarias para repetir la comparación y se examinan las diferencias que aparecen en la salida.

Se emplean tres tipos de evidencia. Las pruebas funcionales comprueban propiedades del programa para entradas conocidas. Un banco de ejemplos multilingües permite contabilizar errores respecto de anotaciones explícitas. Finalmente, las trazas de procesamiento permiten analizar decisiones sobre documentación extensa, donde anotar exhaustivamente cada hecho requiere una lectura especializada. En cada caso se identifica qué parte del sistema se mantiene fija y qué resultado se observa.

== Planificación y evolución de la propuesta

La propuesta distribuyó 300 horas de dedicación a lo largo de 16 semanas. La planificación combinaba la revisión bibliográfica con el desarrollo incremental y reservaba el tramo final para la evaluación y la memoria. La tabla resume el presupuesto de trabajo previsto y los productos que permiten seguir su evolución.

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
), caption: [Distribución de horas estimada en la planificación inicial.])

El desarrollo modificó varias decisiones de la propuesta. El planteamiento inicial organizaba el rastreo por portales y contemplaba adaptadores para el ámbito europeo, el CDTI y SPRI. La implementación trasladó la definición de oportunidad y las exclusiones a la configuración. Los recorridos se descubren por fuente y pueden conservarse localmente para su reproducción. Las trazas documentales estudiadas se concentran en fuentes europeas.

También cambió la forma de representar el perfil. La propuesta partía de un formulario con campos predefinidos y pesos ajustables. El desarrollo condujo a un cuestionario derivado de las condiciones extraídas y a una ponderación definida en configuración. Este cambio permite estudiar qué preguntas resuelven dudas compartidas por varias ayudas y conservar la relación entre cada pregunta y los requisitos que la motivan.

=== Coste del prototipo

El principal recurso previsto fue la dedicación de 300 horas. Los ensayos se ejecutaron con equipo disponible y servicios locales, sin imputar una tarifa por petición. Para presupuestar una implantación habría que sumar el coste de personal, el almacenamiento y la electricidad del procesamiento inicial y de las actualizaciones. El beneficio dependería del tiempo ahorrado por búsqueda y del coste de revisar recomendaciones erróneas. Sin una medición de uso no se puede estimar el retorno económico.

#pagebreak(weak: true)
== Arquitectura de los componentes

El prototipo separa la adquisición de información de su uso para recomendar financiación:

- *Crawlstr* se plantea como un motor genérico de rastreo y extracción. Recibe una definición de los registros y de las propiedades que se buscan, localiza colecciones y construye un catálogo con las fuentes y evidencias encontradas. Su funcionamiento no depende de que los registros sean convocatorias.
- *Funding Agent* utiliza ese catálogo y añade una capa orientada a la financiación. Interpreta las condiciones de las convocatorias, genera preguntas para completar el perfil del solicitante y proporciona la interfaz de búsqueda y consulta.

Ambos componentes comparten los clientes de inferencia y utilizan la misma base PostgreSQL con la extensión pgvector. Las operaciones que dependen de la publicación de una convocatoria se ejecutan antes de la sesión del solicitante.

#diagrama("arquitectura", [Arquitectura de Crawlstr y Funding Agent, servicios de inferencia y almacenamiento compartido.]) <arquitectura>

El intercambio principal se produce a través del *registro persistido*. Cada registro dispone de un resumen, un vector y una colección de secciones. Una sección puede enlazar varios documentos y un mismo documento puede estar asociado a muchas fichas. La aplicación conserva en un esquema propio las condiciones que referencia el cuestionario y la relación de cada una con sus preguntas. Esta separación permite actualizar el catálogo y revisar las preguntas como operaciones diferentes, manteniendo el vínculo con la evidencia de origen.

== Tecnologías utilizadas

El prototipo combina herramientas de desarrollo, navegación, almacenamiento e inferencia:

- *Python* es el lenguaje de implementación de Crawlstr y Funding Agent y permite integrar los clientes, los modelos y el procesamiento documental.
- *Playwright y Chromium* permiten controlar el navegador, observar las páginas y ejecutar las acciones necesarias para recorrer los listados y acceder a las fichas.
- *PostgreSQL y pgvector* almacenan registros, documentos, metadatos y vectores. La extensión permite comparar representaciones vectoriales dentro de la base de datos.
- *Ollama* se utiliza en la configuración local para servir modelos de generación y representación. Es una opción de despliegue: las operaciones también pueden dirigirse a servicios accesibles por API cuando estos son compatibles con el cliente correspondiente.
- *Streamlit* proporciona la interfaz de la aplicación para introducir el perfil, revisar recomendaciones y consultar convocatorias.

=== Modelos

Los dos proyectos distinguen varias operaciones de inferencia. El *cliente de decisión* recibe alternativas explícitas y devuelve una elección o una distribución sobre ellas. El *generador* produce una estructura JSON de acuerdo con un esquema. El *codificador vectorial* representa textos para búsqueda y comparación, y el *extractor de entidades* localiza valores en el resumen. Separar estas funciones permite observar si un error se produce al localizar contenido, interpretarlo o comunicarlo.

#figure(table(
  columns: (1.5fr, 0.62fr, 2.45fr),
  table.header([Modelo y tarjeta], [Parámetros], [Uso en el proyecto]),
  [#link("https://huggingface.co/LiquidAI/d1-2B")[Liquid AI d1-2B]], [1,92 mil millones], [Decisiones de navegación, detección y relevancia de evidencias, evaluación de condiciones y citas.],
  [#link("https://huggingface.co/LiquidAI/LFM3-1.7B")[Liquid AI LFM3-1.7B]], [1,73 mil millones], [Generación de etiquetas para el esquema de Crawlstr y respuestas de consulta documental.],
  [#link("https://huggingface.co/Qwen/Qwen3.5-4B")[Qwen3.5-4B]], [4 mil millones], [Generación y consolidación de preguntas para el cuestionario.],
  [#link("https://huggingface.co/google/embeddinggemma-300m")[EmbeddingGemma 300M]], [300 millones], [Representación de resúmenes, fragmentos, preguntas y registros para recuperación y comparación.],
  [#link("https://huggingface.co/fastino/gliner2.5-multi-v1")[GLiNER2.5 multi v1]], [287 millones], [Extracción multilingüe de campos y posiciones en los resúmenes.],
), caption: [Modelos de la configuración local, número de parámetros indicado por sus autores y funciones en el prototipo.])

La distinción entre decisiones y generación tiene consecuencias prácticas. Para paginar, la aplicación puede enumerar los controles disponibles. Para formular una pregunta común a varias condiciones necesita generar una expresión nueva. En este segundo caso, el esquema indica qué campos se esperan en la salida y el código valida después los identificadores referenciados.

El catálogo conserva los vectores para reutilizarlos en cada búsqueda. Durante la sesión solo es preciso codificar la descripción, recuperar las candidatas y evaluar las condiciones con el perfil actualizado.
