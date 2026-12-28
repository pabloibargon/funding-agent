#import "../assets/figuras.typ": diagrama
= Introducción <inicio>

Una cooperativa que quiere ensayar un sistema de riego escribe «ahorro de agua» en un buscador de ayudas. Entre los resultados encuentra una ayuda para comprar sensores agrícolas y otra que exige formar un consorcio de investigación coordinado por una universidad. ¿Cuál de las dos le conviene? Para decidirlo necesita saber qué gastos puede cubrir con la primera y qué papel podría desempeñar en el consorcio de la segunda.

En las ayudas a la investigación, el desarrollo y la innovación (I+D+i), el título suele describir el problema que se quiere resolver, mientras que las condiciones de participación se reparten entre la ficha, las bases y sus anexos. Quien busca financiación tiene que reconstruir a partir de esos documentos qué se exige a un proyecto como el suyo.

== Contexto y motivación

Al comparar varias líneas de financiación, la entidad pasa del listado de resultados a las fichas que le interesan y, desde allí, a las bases o los programas de trabajo. A menudo vuelve a leer un documento que ya consultó para otra convocatoria o a comprobar si cumple una condición que depende de un dato conocido, como su lugar de establecimiento.

El coste más difícil de percibir es el de una *oportunidad descartada antes de abrir la ficha*. Si un sistema confunde una nueva convocatoria con la resolución de una edición anterior, las fases posteriores ya no tendrán ocasión de corregir el error. En cambio, cuando falta un dato de la entidad, todavía es posible preguntárselo. Esta asimetría explica por qué el trabajo presta especial atención al momento en que se toma cada decisión y a la posibilidad de revisarla.

Como el *coste de la inferencia* crece con el número de fichas y anexos, el prototipo recurre a modelos compactos que pueden ejecutarse en CPU y los consulta solo cuando hace falta interpretar el contenido.

El sistema reúne en un único registro todo lo que el portal publica sobre cada oportunidad de financiación, desde el anuncio en el listado hasta los documentos enlazados en la ficha. A partir de una descripción de su actividad, el solicitante recibe una lista razonada de oportunidades y puede consultar las bases o completar su perfil a medida que surgen dudas.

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

*Responsabilidad.* Además de respetar las reglas de acceso de cada portal durante el rastreo @robots, el sistema debe distinguir entre una duda que el solicitante puede resolver aportando un dato y un incumplimiento confirmado que puede excluir la ayuda.

*Diversidad lingüística.* ¿Encontrará una empresa que consulta en euskera una ayuda publicada en catalán? La #link(<eval-multi>)[evaluación multilingüe] compara las consultas con las fichas originales mediante EmbeddingGemma @embeddinggemma.

== Enfoque y método

El agente identifica la colección y el navegador verifica que puede recuperarla de nuevo. Para aislar los errores de interpretación también se procesan fichas de dirección conocida.

== Planificación

#diagrama("planificacion", [Cronograma previsto por semanas. El tramo central corresponde al desarrollo del prototipo.]) <cronograma>

La #link(<plan>)[planificación] distribuye 300 horas en 16 semanas.

== Productos obtenidos

- *Crawlstr* construye el catálogo y conserva la procedencia de los datos.
- *Funding Agent* ordena las ayudas y responde con citas.
- Los *bancos de evaluación* reúnen anotaciones, predicciones y programas de análisis.

== Organización de la memoria

- #link(<estado>)[Antecedentes] y #link(<metodo>)[metodología] explican las decisiones de diseño.
- #link(<rastreo>)[Rastreo] y #link(<campos>)[extracción] siguen una convocatoria desde el portal hasta sus evidencias.
- El capítulo de #link(<motor>)[recomendación y consulta] explica cómo se utiliza el catálogo.
- La #link(<evaluacion>)[evaluación] presenta cada prueba junto con sus resultados y compara el rendimiento entre portales.
- La #link(<discusion>)[discusión] y las #link(<conclusiones>)[conclusiones] interpretan los hallazgos y proponen nuevas pruebas.
- Los anexos reúnen las #link(<anexo>)[instrucciones de reproducción], los #link(<ukri>)[ejemplos de navegación] y una #link(<interfaz>)[sesión de uso de la aplicación].
