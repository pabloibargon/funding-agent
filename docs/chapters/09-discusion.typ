#set par(leading: 0.5em, spacing: 0.68em)
= Discusión <discusion>

== Qué errores llegan al solicitante

Una empresa puede detectar que una recomendación encaja mal con su actividad al leer el resumen. Le resulta mucho más difícil descubrir que otra ayuda, quizá más adecuada, quedó fuera de la lista. La posibilidad de corregir un error depende del punto del proceso en el que se produce.

- *Durante el rastreo*, descartar una colección deja fuera del catálogo todas las oportunidades que contiene. Las búsquedas posteriores se realizan sobre una oferta incompleta.
- *Durante la extracción*, omitir un requisito puede hacer que una ayuda parezca accesible para una entidad que carece de una condición indispensable.
- *Durante la consulta*, una respuesta incompleta resulta más fácil de revisar si el solicitante puede abrir directamente el pasaje del que procede.

Esta diferencia ayuda a interpretar los #link(<res-orden>)[resultados de la ordenación]. Una convocatoria puede ocupar el primer puesto porque su finalidad coincide con el proyecto y, al mismo tiempo, tener una valoración de elegibilidad equivocada. Para el solicitante importa saber tanto por qué apareció la ayuda como qué requisitos quedan por comprobar.

== Qué aporta la estructura de los documentos

Un manual general puede mencionar la elegibilidad en numerosos apartados. Al buscar esa palabra en todos los documentos de una convocatoria, varios de esos apartados pueden desplazar a las bases que especifican quién puede participar.

La #link(<res-fuentes>)[comparación de estrategias documentales] muestra cómo ayuda la organización de la ficha. Cuando el portal sitúa un enlace bajo el encabezado «Condiciones de participación», ofrece una pista sobre la función del documento. Seguir ese enlace permitió recuperar pasajes más específicos en las fichas que remitían a anexos distintos.

Cuando varias convocatorias comparten un anexo, la dificultad se traslada al interior del documento. Dos búsquedas que utilizan el mismo texto de consulta sobre los mismos párrafos producen la misma selección. Para distinguir las condiciones de cada línea de ayuda hace falta conservar también la relación entre el párrafo y el apartado al que pertenece.

== Cuándo merece la pena preguntar

Una condición pendiente justifica una pregunta de seguimiento si la respuesta del solicitante puede cambiar la evaluación. Esto ocurre, por ejemplo, cuando las bases restringen la participación según el tamaño de la entidad y el perfil todavía carece de ese dato.

En la #link(<res-eleg>)[prueba de elegibilidad], los doce textos administrativos se clasificaron como indeterminados. El efecto es distinto al de un perfil incompleto. Por muchos datos que aporte la persona, una fecha de publicación seguirá siendo una propiedad de la convocatoria. Pedir más información en ese punto alarga el cuestionario sin resolver la causa de la duda.

Una forma de valorar el cuestionario es observar qué cambia después de cada ronda. Si una sola respuesta permite resolver varios requisitos pendientes, se reduce el trabajo del solicitante. Si tras contestar se mantienen las mismas dudas, interesa revisar qué evidencia motivó la pregunta y si el sistema pidió el dato adecuado.

La distinción entre lo que sabe la persona y lo que dice la documentación también afecta a la #link(<res-consulta>)[consulta de las bases]. Cuando falta un dato en el resumen, el sistema puede ofrecer otra cifra relacionada y acompañarla de una cita válida. Para quien necesita decidir si prepara una solicitud, esa respuesta deja la pregunta abierta.

En la práctica conviene distinguir tres situaciones al revisar una respuesta.

- *El dato aparece en la fuente.* El lector puede comprobar el valor y las condiciones a las que se aplica.
- *La fuente solo resuelve parte de la pregunta.* La respuesta debe identificar qué aspecto queda pendiente para que el lector sepa qué buscar en los anexos.
- *El dato falta en los pasajes recuperados.* La abstención evita presentar una conclusión que el lector podría tomar por cierta. Queda por averiguar si el dato falta en las bases o si la búsqueda dejó fuera el pasaje pertinente.

== Sostenibilidad, ética y diversidad

*Eficiencia de los modelos.* El sistema reparte el trabajo según la frecuencia con que se realiza cada tarea. Preparar el cuestionario exige comparar y reformular preguntas. Esa operación se ejecuta antes de la sesión y utiliza el modelo de mayor tamaño de la configuración. Durante la búsqueda se reutilizan las preguntas y los vectores calculados al incorporar los documentos al catálogo.

Esta distribución permite reservar la generación de texto para las tareas que requieren redactar una salida. Para decidir si una condición se cumple, el modelo de decisión elige entre alternativas ya definidas. El número de veces que se repite esta operación importa especialmente al ejecutar el sistema en CPU.

La #link(<agrupacion>)[prueba de agrupación] ilustra el coste de intentar acortar la lectura. En la selección jerárquica se necesitaron 250 decisiones adicionales para reducir en nueve los textos finales. La utilidad de ese esfuerzo depende de cuánto trabajo de revisión evita y de si conserva las excepciones que afectan al solicitante.

*Acceso a los portales.* El rastreador aplica las #link(<acceso>)[reglas de acceso] de cada sitio. Durante la incorporación de las fichas autonómicas se dejaron al menos tres segundos entre descargas sucesivas de un mismo proceso. Si varios procesos consultan a la vez un portal, coordinar las pausas por dominio permite controlar la frecuencia total de acceso.

*Diversidad lingüística.* Formular una consulta en la lengua del solicitante es solo una parte del acceso multilingüe. Una vez localizada la ayuda, el sistema todavía tiene que reconocer las condiciones en la lengua de publicación. Si falla en ese segundo paso, el usuario encuentra la ficha, pero debe interpretar las bases por su cuenta.

La #link(<panel-rec>)[comparación por lengua] permite separar ambos efectos. Para valorar el servicio que recibe cada usuario conviene observar la posición de la convocatoria y comprobar después qué requisitos llegan a la aplicación. Esta distinción orienta la #link(<futuro>)[comparación de modelos multilingües].

*Privacidad.* Las respuestas del perfil se conservan durante la sesión y se envían a los servicios de inferencia configurados. Ejecutar esos servicios en el equipo local permite procesar la información dentro del entorno del solicitante. Si se configura un proveedor externo, el usuario debe conocer el destino de sus datos antes de completar el cuestionario.

== Limitaciones <limites>

*Capacidad de los modelos.* La ejecución en CPU motivó la elección de dos modelos de lenguaje de menos de dos mil millones de parámetros. LFM3-1.7B redacta las respuestas y d1-2B comprueba si las citas las respaldan. Este último también decide qué evidencias conservar y cómo valorar el perfil.

El tamaño reducido de ambos modelos puede explicar parte de los errores observados al combinar condiciones o interpretar límites. El generador debe conservar el sentido de la regla y el verificador detectar si la respuesta la contradice. Como ambos se evaluaron juntos, queda por medir cuánto aporta un modelo más capaz en cada función.

*Lectura de documentos escaneados.* Crawlstr extrae el texto que contiene cada página del PDF. Cuando las bases se publican como imágenes escaneadas, el sistema necesita reconocimiento óptico de caracteres (OCR) para acceder a su contenido. Una tabla de importes escaneada puede quedar fuera del índice aunque el resto del documento se haya procesado correctamente.

*Requisitos repartidos entre varios pasajes.* La búsqueda dentro de una ficha selecciona un conjunto limitado de fragmentos. Si una sección queda fuera, también se pierde el acceso a los anexos enlazados exclusivamente desde ella. Esto afecta sobre todo a las condiciones cuya interpretación exige reunir una regla general y una excepción publicada por separado.

Ampliar el contexto alrededor del texto recuperado ayuda cuando la excepción está en el mismo párrafo. Cuando figura en otro documento, la aplicación puede presentar una regla incompleta incluso si reproduce con exactitud todas las palabras del pasaje seleccionado.

*Diagnóstico de las dudas sobre elegibilidad.* El estado «indeterminada» reúne situaciones que requieren intervenciones distintas. A veces falta un dato del perfil. En otras ocasiones, la documentación resulta ambigua o el modelo carece de confianza para decidir si el requisito se aplica.

La distinción tiene una consecuencia práctica. El solicitante puede completar su perfil, pero necesita consultar las bases para resolver una ambigüedad documental. Al tratar ambos casos de la misma manera, el sistema puede seguir solicitando datos aunque la respuesta se encuentre en otro apartado de la convocatoria.

*Interpretación de límites y cantidades.* Una condición económica vincula una cifra con un concepto y una relación de comparación. Para evaluar un presupuesto hay que saber si la cifra expresa un mínimo, un máximo o la cuantía total disponible. El #link(<panel-consulta>)[análisis de las respuestas] encontró una inversión del sentido de un límite que superó la verificación de citas.

El solicitante puede seguir el enlace y comprobar el texto original. La dificultad pendiente es que el verificador detecte por sí mismo cuándo la respuesta cambia el conjunto de proyectos admitidos, incluso si conserva la cifra y la unidad de la fuente.
