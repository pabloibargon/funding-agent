#set par(leading: 0.5em, spacing: 0.68em)
= Discusión <discusion>

== Qué errores llegan al solicitante

Mientras que Online-Mind2Web @xue2025onlinemind2web mide si el agente completa la tarea, para vigilar convocatorias interesa saber también qué parte de la oferta llega al catálogo. Crawlstr recuperó en orden las #link(<res-nav>)[120 fichas visibles], aunque la prueba solo abarcó el listado inicial de cada portal.

- *Durante el rastreo*, una página omitida deja fuera del catálogo todas las oportunidades que contiene.
- *Durante la extracción*, omitir un requisito puede hacer que una ayuda parezca accesible para una entidad que carece de una condición indispensable.
- *Durante la consulta*, una respuesta incompleta resulta más fácil de revisar si el solicitante puede abrir directamente el pasaje del que procede.

Esta diferencia ayuda a interpretar los #link(<res-orden>)[resultados de la ordenación]. Una convocatoria puede ocupar el primer puesto porque su finalidad coincide con el proyecto y, al mismo tiempo, tener una valoración de elegibilidad equivocada. Para el solicitante importa saber tanto por qué apareció la ayuda como qué requisitos quedan por comprobar.

== Qué aporta la estructura de los documentos

Un manual general puede mencionar la elegibilidad en numerosos apartados. Al buscar esa palabra en todos los documentos de una convocatoria, varios de esos apartados pueden desplazar a las bases que especifican quién puede participar.

En la #link(<res-fuentes>)[comparación de estrategias documentales], la propia estructura de la ficha ayudó a identificar la función de los anexos. Un enlace bajo el encabezado «Condiciones de participación», por ejemplo, orienta la búsqueda hacia el documento pertinente, lo que permitió recuperar pasajes más específicos cuando las fichas remitían a anexos distintos.

Cuando varias convocatorias comparten un anexo, repetir la misma consulta sobre los mismos párrafos conduce a idéntica selección. Para distinguir qué condiciones corresponden a cada línea de ayuda hace falta conservar también la relación entre el párrafo y el apartado al que pertenece.

== Cuándo merece la pena preguntar

Una condición pendiente justifica una pregunta de seguimiento si la respuesta del solicitante puede cambiar la evaluación. Esto ocurre, por ejemplo, cuando las bases restringen la participación según el tamaño de la entidad y el perfil todavía carece de ese dato.

Los 12 textos administrativos que quedaron pendientes en la #link(<res-eleg>)[prueba de elegibilidad] ilustran el riesgo de interpretar toda duda como una carencia del perfil. Por muchos datos que aporte la persona, una fecha de publicación seguirá siendo una propiedad de la convocatoria, por lo que insistir en pedir aclaraciones solo alarga el cuestionario.

Para valorar la utilidad del cuestionario conviene observar cuántos requisitos se resuelven con cada respuesta. Si al terminar una ronda persisten las mismas dudas, merece la pena revisar el pasaje que motivó la pregunta y comprobar si se pidió el dato adecuado.

La distinción entre lo que sabe la persona y lo que dice la documentación también afecta a la #link(<res-consulta>)[consulta de las bases]. Cuando falta un dato en el resumen, el sistema puede ofrecer otra cifra relacionada y acompañarla de una cita válida. Para quien necesita decidir si prepara una solicitud, esa respuesta deja la pregunta abierta.

En la práctica conviene distinguir tres situaciones al revisar una respuesta.

- *El dato aparece en la fuente.* El lector puede comprobar el valor y las condiciones a las que se aplica.
- *La fuente solo resuelve parte de la pregunta.* La respuesta debe identificar qué aspecto queda pendiente para que el lector sepa qué buscar en los anexos.
- *El dato falta en los pasajes recuperados.* La abstención evita presentar una conclusión que el lector podría tomar por cierta. Queda por averiguar si el dato falta en las bases o si la búsqueda dejó fuera el pasaje pertinente.

== Sostenibilidad, ética y diversidad

*Eficiencia de los modelos.* Como comparar y reformular las preguntas del cuestionario exige recurrir al modelo de mayor tamaño de la configuración, esta tarea se realiza antes de que comience la sesión. Durante la búsqueda se reutilizan tanto las preguntas como los vectores calculados al incorporar los documentos al catálogo.

La valoración de los requisitos, en cambio, se repite por cada condición que se contrasta con el perfil. Al trabajar en CPU resulta especialmente útil que el modelo pueda elegir entre alternativas ya definidas y reservar la generación de texto para las respuestas que requieren una explicación.

En la #link(<agrupacion>)[prueba de agrupación] con selección jerárquica, reducir en nueve los textos que debía leer el solicitante exigió 250 decisiones adicionales. Para valorar si compensa ese esfuerzo hay que considerar cuánto tiempo de revisión ahorra y si se conservan las excepciones que afectan al solicitante.

*Acceso a los portales.* El rastreador aplica las #link(<acceso>)[reglas de acceso] de cada sitio. Durante la incorporación de las fichas autonómicas se dejaron al menos tres segundos entre descargas sucesivas de un mismo proceso. Si varios procesos consultan a la vez un portal, coordinar las pausas por dominio permite controlar la frecuencia total de acceso.

*Diversidad lingüística.* Cuando el solicitante encuentra una ayuda publicada en otra lengua, todavía necesita saber si cumple las condiciones. Si el sistema reconoce la afinidad del proyecto pero falla al extraer los requisitos en la lengua de publicación, el usuario tendrá que interpretar las bases por su cuenta.

Para valorar el servicio que recibe cada usuario conviene complementar la #link(<panel-rec>)[comparación por lengua] con un examen de los requisitos que llegan a la aplicación una vez localizada la convocatoria. Ambas medidas orientan la #link(<futuro>)[comparación de modelos multilingües].

*Privacidad.* Las respuestas del perfil se conservan durante la sesión y se envían a los servicios de inferencia configurados. Ejecutar esos servicios en el equipo local permite procesar la información dentro del entorno del solicitante. Si se configura un proveedor externo, el usuario debe conocer el destino de sus datos antes de completar el cuestionario.

== Limitaciones <limites>

*Uso por solicitantes.* La #link(<interfaz>)[sesión ilustrada] utiliza un perfil ficticio. Sin pruebas con usuarios ni tareas cronometradas, se desconoce si la asistencia reduce el tiempo de análisis frente a la búsqueda manual.

*Capacidad de los modelos.* Para que el sistema pudiera ejecutarse en CPU se eligieron dos modelos compactos, LFM3-1.7B para redactar las respuestas y d1-2B para comprobar su respaldo. Como se evaluaron juntos, queda por medir el efecto de sustituir cada uno por separado.

*Lectura de documentos escaneados.* Una tabla de importes puede quedar fuera del índice aunque Crawlstr haya procesado correctamente el resto del PDF. Esto ocurre cuando la tabla se publica como imagen y hace falta aplicar reconocimiento óptico de caracteres (OCR) para leerla.

*Requisitos repartidos entre varios pasajes.* Como la búsqueda selecciona un número limitado de fragmentos por ficha, dejar fuera una sección implica perder también el acceso a los anexos enlazados exclusivamente desde ella. El riesgo es especialmente alto cuando una regla general y la excepción que la matiza se publican por separado.

Ampliar el contexto alrededor del texto recuperado ayuda cuando la excepción está en el mismo párrafo. Cuando figura en otro documento, la aplicación puede presentar una regla incompleta incluso si reproduce con exactitud todas las palabras del pasaje seleccionado.

*Diagnóstico de las dudas sobre elegibilidad.* Una condición puede quedar «indeterminada» tanto si falta un dato del perfil como si la documentación resulta ambigua o el modelo carece de confianza para decidir si el requisito se aplica.

En el primer caso, una pregunta al solicitante puede resolver la duda. En los demás conviene revisar las bases antes de pedirle más información, ya que la respuesta podría encontrarse en otro apartado de la convocatoria.

*Interpretación de límites y cantidades.* Una condición económica vincula una cifra con un concepto y una relación de comparación. Para evaluar un presupuesto hay que saber si la cifra expresa un mínimo, un máximo o la cuantía total disponible. En la #link(<panel-consulta>)[prueba de consulta], el verificador aceptó una respuesta que situaba por debajo de 50 000 euros el presupuesto de los proyectos admitidos por Renove Smart Industry, aunque la fuente exigía superar esa cifra.

El solicitante puede seguir el enlace y comprobar el texto original. La dificultad pendiente es que el verificador detecte por sí mismo cuándo la respuesta cambia el conjunto de proyectos admitidos, incluso si conserva la cifra y la unidad de la fuente.
