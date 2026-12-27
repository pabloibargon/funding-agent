#import "../assets/figuras.typ": diagrama
= Introducción <inicio>

Una cooperativa busca ayudas para ensayar un sistema de riego. Al escribir «ahorro de agua» encuentra dos convocatorias. Una financia la compra de sensores para explotaciones agrarias. La otra exige que una universidad coordine un consorcio de investigación. ¿En cuál encaja su proyecto? La respuesta depende de qué gastos pretende cubrir y de qué papel asumiría en el consorcio.

En las ayudas a la investigación, el desarrollo y la innovación (I+D+i), el título suele describir el problema que se quiere resolver. Los requisitos de participación se reparten entre la ficha, las bases y sus anexos. Quien busca financiación necesita reunir esas condiciones y averiguar cuáles afectan a su proyecto.

== Contexto y motivación

Para una entidad que estudia varias líneas de financiación, la lectura empieza en un listado. Se descartan resultados, se abren fichas y se consultan bases o programas de trabajo. Parte de ese esfuerzo se repite en cada búsqueda. Un mismo documento puede acompañar a numerosas convocatorias y una misma característica de la entidad, como su lugar de establecimiento, puede resolver varias dudas.

El coste más difícil de percibir es el de una *oportunidad descartada antes de abrir la ficha*. Si un sistema confunde una nueva convocatoria con la resolución de una edición anterior, las fases posteriores ya no tendrán ocasión de corregir el error. En cambio, cuando falta un dato de la entidad, todavía es posible preguntárselo. Esta asimetría explica por qué el trabajo presta especial atención al momento en que se toma cada decisión y a la posibilidad de revisarla.

El *coste de la inferencia* aumenta con el número de fichas y anexos. Para trabajar en CPU, el prototipo usa modelos compactos y reserva sus llamadas para las decisiones que requieren interpretar el contenido.

La unidad de trabajo elegida es la oportunidad individual de solicitar financiación. Su representación reúne la información publicada en el listado, la ficha de detalle y los documentos que esta enlaza. El solicitante aporta una descripción de su actividad y puede completar datos a medida que examina los resultados. El punto de llegada es una lista razonada de oportunidades que merece la pena estudiar y un medio para consultar su documentación.

== Objetivos y preguntas de investigación

=== Objetivo general y objetivos específicos

El objetivo general es diseñar, implementar y evaluar un sistema multiagente que permita pasar de la exploración de un portal de financiación a la consulta de una convocatoria concreta, conservando el fundamento documental de las decisiones intermedias.

Se establecen cinco objetivos específicos con los siguientes #link(<criterios-oe>)[criterios de éxito].

- *OE1. Descubrir listados en directo.* Recuperar el 100 % de las fichas visibles en los tres listados de referencia, en el mismo orden y sin añadir fichas.
- *OE2. Conservar la procedencia.* Vincular el 100 % de los fragmentos de fichas y anexos con su fuente y su posición en el documento.
- *OE3. Extraer campos y condiciones.* Alcanzar una F1 mínima del 70 % en atributos, conservar al menos el 75 % de las oraciones pertinentes y limitar al 10 % las repeticiones literales.
- *OE4. Priorizar y aclarar.* Acertar al menos el 80 % en primera posición y el 70 % en elegibilidad. Ofrecer una pregunta vinculada en al menos el 90 % de los casos pendientes.
- *OE5. Responder con citas.* Verificar todas las citas y alcanzar un mínimo del 80 % de aciertos con respaldo y de abstenciones sin él.

=== Hipótesis y preguntas de investigación <preguntas>

La hipótesis es que un sistema multiagente que combine navegación web, extracción estructurada y recuperación semántica permite automatizar la identificación y priorización de convocatorias de financiación y proporcionar respuestas fundamentadas en evidencias documentales trazables.

*PI1.* ¿Cómo puede un agente reconocer listados en distintos portales, reutilizar el recorrido y detectar cambios en la estructura de las páginas?

*PI2.* ¿Cómo influyen la división del texto y la selección de fragmentos en la recuperación de requisitos de elegibilidad en fichas y anexos extensos?

*PI3.* ¿Hasta qué punto la verificación de citas evita que el sistema responda sin respaldo documental o interprete mal una condición?

== Impacto en sostenibilidad, ética y diversidad

*Sostenibilidad.* El mayor coste de procesamiento se concentra en la lectura inicial. Conservar los vectores y las evidencias permite reutilizarlos cada vez que una entidad consulta el catálogo.

*Responsabilidad.* El rastreo debe respetar las reglas de acceso de cada portal @robots. Para el solicitante, una distinción es decisiva. Un dato que falta en su perfil puede motivar una pregunta, mientras que un incumplimiento confirmado puede excluir la ayuda.

*Diversidad lingüística.* ¿Encontrará una empresa que consulta en euskera una ayuda publicada en catalán? La #link(<eval-multi>)[evaluación multilingüe] compara las consultas con las fichas originales mediante EmbeddingGemma @embeddinggemma.

== Enfoque y método

El agente identifica la colección y el navegador verifica que puede recuperarla de nuevo. Para aislar los errores de interpretación también se procesan fichas de dirección conocida.

== Planificación

#diagrama("planificacion", [Cronograma previsto por semanas. El tramo central corresponde al desarrollo del prototipo.]) <cronograma>

La #link(<plan>)[planificación] distribuye 300 horas en dieciséis semanas.

== Productos obtenidos

- *Crawlstr* construye el catálogo y conserva la procedencia de los datos.
- *Funding Agent* ordena las ayudas y responde con citas.
- Los *bancos de evaluación* reúnen anotaciones, predicciones y programas de análisis.

== Organización de la memoria

- #link(<estado>)[Antecedentes] y #link(<metodo>)[metodología] explican las decisiones de diseño.
- #link(<rastreo>)[Rastreo] y #link(<campos>)[extracción] siguen una convocatoria desde el portal hasta sus evidencias.
- #link(<motor>)[Recomendación] e #link(<interfaz>)[interfaz] muestran cómo se utiliza el catálogo.
- El #link(<evaluacion>)[diseño de la evaluación] y los #link(<resultados>)[resultados] permiten comparar los métodos.
- La #link(<discusion>)[discusión] y las #link(<conclusiones>)[conclusiones] interpretan los hallazgos y proponen nuevas pruebas.

- El #link(<anexo>)[anexo] explica cómo reproducir los análisis y ejecutar el prototipo.
