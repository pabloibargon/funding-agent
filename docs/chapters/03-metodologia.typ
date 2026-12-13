#import "../assets/figuras.typ": diagrama
= Metodología y arquitectura

== Estrategia de investigación

El trabajo sigue la estrategia de diseño y creación descrita por #cite(<oates2006>, form: "prose"). La construcción del prototipo permite someter decisiones de diseño a prueba con entradas comparables. El ciclo comienza al identificar un problema observable, por ejemplo, que una búsqueda por similitud devuelve principalmente anexos comunes a muchas ayudas. A continuación se modifica una decisión, se conservan las entradas necesarias para repetir la comparación y se examinan las diferencias que aparecen en la salida.

Se emplean tres tipos de evidencia. Las pruebas funcionales comprueban propiedades del programa para entradas conocidas. Un banco de ejemplos bilingües permite contabilizar errores respecto de anotaciones explícitas. Finalmente, las trazas de procesamiento permiten analizar decisiones sobre documentación extensa, donde anotar exhaustivamente cada hecho requiere una lectura especializada. En cada caso se identifica qué parte del sistema se mantiene fija y qué resultado se observa.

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

El desarrollo modificó varias decisiones de la propuesta. El planteamiento inicial organizaba el rastreo por portales y contemplaba adaptadores para el ámbito europeo, el CDTI y SPRI. La implementación trasladó la definición de oportunidad y las exclusiones a la configuración. Los flujos guardados corresponden al portal europeo de financiación y licitaciones, a la Base de Datos Nacional de Subvenciones (BDNS) y al portal de empresas de Castilla y León. Las trazas documentales estudiadas se concentran en fuentes europeas.

También cambió la forma de representar el perfil. La propuesta partía de un formulario con campos predefinidos y pesos ajustables. El desarrollo condujo a un cuestionario derivado de las condiciones extraídas y a una ponderación definida en configuración. Este cambio permite estudiar qué preguntas resuelven dudas compartidas por varias ayudas y conservar la relación entre cada pregunta y los requisitos que la motivan.

== Arquitectura de los componentes

Crawlstr se ocupa de la adquisición y del enriquecimiento del catálogo. Funding Agent lee ese catálogo, genera preguntas y proporciona la interfaz de búsqueda y consulta. Ambos componentes comparten los clientes de inferencia y utilizan la misma base PostgreSQL con la extensión pgvector. Las operaciones que dependen de la publicación de una convocatoria se ejecutan antes de la sesión del solicitante.

#diagrama("arquitectura", [Arquitectura de Crawlstr y Funding Agent, servicios de inferencia y almacenamiento compartido.]) <arquitectura>

El intercambio principal se produce a través del registro persistido. Cada registro dispone de un resumen, un vector y una colección de secciones. Una sección puede enlazar varios documentos y un mismo documento puede estar asociado a muchas fichas. La aplicación conserva en un esquema propio las condiciones que referencia el cuestionario y la relación de cada una con sus preguntas.

== Servicios de inferencia y configuración

Los dos proyectos distinguen tres operaciones de inferencia. El cliente de decisión recibe alternativas explícitas y devuelve una elección o una distribución sobre ellas. El generador produce una estructura JSON de acuerdo con un esquema. El codificador vectorial representa textos para búsqueda y comparación. Separar estas funciones permite observar si un error se produce al localizar contenido, interpretarlo o comunicarlo.

#figure(table(
  columns: (1.1fr, 1.36fr, 1.65fr),
  table.header([Operación], [Configuración local], [Uso principal]),
  [Decisión web y documental], [`d1:extraction`], [Acciones, enunciados y redundancia],
  [Decisión de la aplicación], [`crawlstr-d1:16k`], [Requisitos y verificación de citas],
  [Generación], [`lfm3`, contexto de 8192 tokens], [Campos candidatos, preguntas y respuestas],
  [Representación], [`embeddinggemma`, 768 dimensiones], [Resúmenes, pasajes y condiciones],
  [Entidades], [GLiNER2.5 multi en CPU], [Valores y posiciones en el resumen],
), caption: [Servicios de la configuración de trabajo de los dos proyectos.])

La distinción entre decisiones y generación tiene consecuencias prácticas. Para paginar, la aplicación puede enumerar los controles disponibles. Para formular una pregunta común a varias condiciones necesita generar una expresión nueva. En este segundo caso, el esquema indica qué campos se esperan en la salida y el código valida después los identificadores referenciados. El cliente compartido de generación fija una temperatura de 0,1 y una semilla de 42.

El procesamiento se distribuye también en el tiempo. Al incorporar una ficha se calculan sus vectores. Una vez enriquecido el catálogo se construye el cuestionario. Durante la sesión se codifica la descripción de la entidad y se evalúan las condiciones de las oportunidades recuperadas. Cuando cambia una respuesta del formulario se puede repetir la evaluación con los mismos candidatos. Esta separación evita volver a navegar o procesar los anexos durante cada interacción.
