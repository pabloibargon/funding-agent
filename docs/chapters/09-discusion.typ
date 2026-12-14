= Discusión <discusion>

== Qué errores llegan al solicitante

El coste de un error depende de cuándo se detecta y de si el solicitante puede corregirlo.

- *Selección.* Si el agente descarta una colección, las ayudas que contiene ni siquiera llegan al catálogo.
- *Extracción.* Si se omite un requisito, la convocatoria sigue visible, pero puede recibir una valoración incorrecta.
- *Consulta.* Si el sistema se abstiene, el solicitante todavía puede abrir la fuente y buscar el dato.

La diferencia entre una convocatoria y un texto administrativo depende del contexto. En la BDNS, una subvención nominativa puede contener la palabra «subvención», identificar al beneficiario y carecer de un procedimiento abierto a otras entidades. En UKRI, el calendario de una ayuda contiene fechas de apertura y cierre, pero aislado del título y de las condiciones aporta poca información para identificarla. La decisión sobre una colección debe considerar también los registros que se apartan del patrón dominante.

La extracción de cantidades plantea un riesgo similar. El resumen de seguridad de semiconductores de UKRI presenta 2,4 millones de libras como fondo total y 240 000 libras como ayuda individual. Una cifra puede coincidir literalmente con el texto y responder a otra pregunta. Por ese motivo se exige que el intervalo recuperado corresponda al campo solicitado.

== Qué aporta la estructura de los documentos

La #link(<res-fuentes>)[comparación de estrategias documentales] muestra por qué importa dónde aparece un enlace. Un manual general puede mencionar la elegibilidad en muchos párrafos y encabezar una búsqueda por similitud. Un enlace bajo el título «Condiciones de participación» aporta una pista más específica sobre la función del documento.

En los registros 117 y 118, las secciones elegidas remiten al mismo anexo. Al buscar la misma propiedad en ambos, se repite el orden de los fragmentos. Incorporar el identificador de la convocatoria y el encabezado a la consulta permitiría distinguir las líneas de ayuda dentro del documento compartido.

#pagebreak(weak: true)
Hay otra consecuencia para la evaluación. Separar aleatoriamente por registro podría colocar los mismos pasajes en desarrollo y prueba. La coincidencia literal observada indica que la partición debería considerar qué anexos comparten los registros. Una separación por programa o por familias de documentos permitiría distinguir el comportamiento ante texto conocido del que se obtiene ante una fuente nueva.

== Coste de preguntar y coste de abstenerse

En la #link(<res-eleg>)[prueba de elegibilidad], el sistema clasificó los doce textos administrativos como condiciones indeterminadas. Una fecha de publicación puede así reducir la puntuación de una convocatoria. Como la fecha no depende del solicitante, responder a todo el cuestionario tampoco resuelve la duda.

Esto sugiere separar la identificación de una obligación aplicable al solicitante de la evaluación de su cumplimiento. La primera pregunta sería si la evidencia plantea un requisito personal o del proyecto. Solo después tendría sentido buscar en el perfil los datos correspondientes. Para medir esta mejora convendría observar cuántas preguntas se formulan por cada condición resuelta y cuántos casos permanecen inciertos al agotar el cuestionario.

Algo parecido ocurre en la consulta documental. La aplicación verifica cada afirmación y conserva las que superan los controles. Si se descarta una excepción, la afirmación que queda puede haber perdido un matiz necesario. El aviso de respuesta parcial dirige al usuario al texto de la fuente. Una prueba específica podría combinar una fecha de cierre y su posible prórroga en dos afirmaciones distintas.

#pagebreak(weak: true)
== Sostenibilidad, ética y diversidad

*Modelos y consumo de recursos.* La ejecución local permitió separar las tareas por coste. EmbeddingGemma, con 300 millones de parámetros, codifica el catálogo. Las decisiones acotadas se delegan a D1 y la redacción de respuestas a LFM3. El modelo de mayor tamaño de la configuración, Qwen3.5 de cuatro mil millones de parámetros, interviene en la preparación del cuestionario fuera de la sesión. Al consultar una oportunidad se reutilizan los vectores de sus documentos y se limita el contexto recuperado.

El número de llamadas influye en el coste. En la ficha de cupones de estrategia de ACCIÓ, los 31 fragmentos seleccionados produjeron 155 enunciados. Tras eliminar duplicados y aplicar el primer umbral, el modelo evaluó 122 y conservó 19. En la #link(<agrupacion>)[prueba de agrupación] europea, la estrategia jerárquica pasó de 200 a 450 decisiones para reducir en nueve los textos finales.

*Acceso responsable.* Además de las #link(<acceso>)[reglas de acceso de Crawlstr], la ingesta autonómica dejó al menos tres segundos entre descargas sucesivas de fichas y anexos del mismo proceso. En un despliegue compartido convendría coordinar las pausas por dominio, pues varias sesiones pueden generar tráfico simultáneo.

*Diversidad lingüística.* La búsqueda multilingüe permite formular la consulta en una lengua y verificar el pasaje en la lengua original. En SPRI, catorce de las veinticuatro consultas situaron la ficha correcta en primer lugar. Sin embargo, ninguno de los seis pasajes de referencia llegó al extractor por la vía HTML. Para mejorar el servicio en euskera importa tanto localizar la convocatoria como encontrar los requisitos dentro de ella.

La arquitectura permite sustituir por separado los modelos de decisión, representación y generación, siempre que admitan las operaciones de cada cliente. Esto facilita #link(<futuro>)[comparar alternativas multilingües] y comprobar en qué etapa mejora la cobertura.

*Decisiones y privacidad.* La interfaz muestra los requisitos pendientes para que el solicitante pueda comprobarlos en la fuente. Las respuestas se conservan en la sesión y se envían a los servicios de inferencia configurados. Conviene informar de estos destinatarios y evitar datos sensibles innecesarios.
#pagebreak(weak: true)
== Limitaciones y amenazas a la validez <limites>

*Cobertura y vigencia.* Los recorridos guardados documentan estructuras observadas en tres portales. La prueba de paginación utiliza páginas controladas y la evaluación documental se concentra en material europeo. Queda por medir la estabilidad de los recorridos ante rediseños y el descubrimiento autónomo de colecciones en CDTI y SPRI. La búsqueda de Funding Agent consulta el catálogo disponible sin excluir automáticamente convocatorias cerradas ni volver a clasificar los tipos de registro. La vigencia y las bases completas deben comprobarse en la publicación oficial.

*Representación de las fuentes.* La extracción de PDF depende de la capa de texto disponible. Los documentos escaneados, las tablas complejas y las condiciones partidas entre páginas pueden perder información. Los enlaces a una página o sección facilitan la revisión, pero no identifican necesariamente un artículo concreto. Una condición omitida en la extracción tampoco participa en la evaluación del perfil. El estado de elegibilidad expresa una estimación a partir del contenido disponible y carece de carácter oficial.

*Validez experimental.* Los perfiles y las consultas se redactaron conociendo el objetivo. Un solo registro anotado por perfil deja fuera otras opciones pertinentes. En la prueba británica se evaluó un requisito por ayuda. En el panel equilibrado cada fuente aporta dos perfiles y cuatro preguntas. El catalán y el euskera proceden de una fuente cada uno, por lo que las diferencias pueden deberse también al tema y la estructura del portal.

*Comparación documental.* Los tres registros europeos comparten documentos y dos producen selecciones idénticas. Las trazas proceden de una versión anterior. Solo se conservan los resultados agregados de la valoración exploratoria de utilidad. Harían falta anotaciones independientes de todos los hechos para comparar la precisión y la cobertura de las estrategias.

*Inferencia y costes.* Los umbrales de decisión requieren calibración. Las cachés compartidas impiden atribuir los tiempos de red a cada alternativa. Se contabilizaron decisiones, pero no se midieron la energía consumida ni la desviación respecto de las 300 horas previstas.

*Evaluación de uso.* La tasa de respuesta mide cuándo se abstiene el sistema. Evaluar la fidelidad exige revisar además cada afirmación y las excepciones que puedan figurar en otros anexos. El ahorro de tiempo y la mejora de la selección siguen pendientes de una #link(<futuro>)[comparación con usuarios].
