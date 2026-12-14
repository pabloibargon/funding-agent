= Discusión

== Qué errores llegan al solicitante

Los resultados permiten distinguir tres momentos en los que puede perderse una oportunidad. En la selección inicial, un rechazo puede impedir que se procese una colección. En la extracción, una omisión puede dejar fuera un requisito que cambiaría la valoración del perfil. En la consulta, la abstención puede ocultar un dato correcto que sigue siendo accesible en la fuente. Estos errores tienen consecuencias distintas y conviene priorizarlos según la posibilidad de recuperar la información.

La diferencia entre una convocatoria y un texto administrativo depende del contexto. En la BDNS, una subvención nominativa puede contener la palabra «subvención», identificar al beneficiario y carecer de un procedimiento abierto a otras entidades. En UKRI, el calendario de una ayuda contiene fechas de apertura y cierre, pero aislado del título y de las condiciones aporta poca información para identificarla. La decisión sobre una colección debe considerar también los registros que se apartan del patrón dominante.

La extracción de cantidades plantea un riesgo similar. El resumen de seguridad de semiconductores de UKRI presenta 2,4 millones de libras como fondo total y 240 000 libras como ayuda individual. Una cifra puede coincidir literalmente con el texto y responder a otra pregunta. Por ese motivo se exige que el intervalo recuperado corresponda al campo solicitado.

== Qué aporta la estructura de los documentos

El experimento documental sugiere que las referencias de una ficha pueden ser más discriminativas que la frecuencia de uso de un archivo. Un manual general puede contener numerosos párrafos sobre elegibilidad y ocupar las primeras posiciones en una consulta semántica. El enlace situado bajo un encabezado sobre condiciones de participación aporta otra pista sobre la función del documento dentro de la convocatoria.

Ese razonamiento también explica la coincidencia entre los registros 117 y 118. Si las secciones elegidas remiten al mismo anexo y las consultas utilizan el mismo nombre de propiedad, el orden documental puede repetirse. Una siguiente iteración podría incorporar al texto de la consulta el identificador de la convocatoria y el encabezado del apartado, y conservar una parte del presupuesto para condiciones generales aplicables a todas las líneas.

#pagebreak(weak: true)
Hay otra consecuencia para la evaluación. Separar aleatoriamente por registro podría colocar los mismos pasajes en desarrollo y prueba. La coincidencia literal observada indica que la partición debería considerar qué anexos comparten los registros. Una separación por programa o por familias de documentos permitiría distinguir el comportamiento ante texto conocido del que se obtiene ante una fuente nueva.

== Coste de preguntar y coste de abstenerse

Los doce controles administrativos acabaron clasificados como indeterminados. La incertidumbre preserva oportunidades que podrían interesar al usuario, pero añade trabajo cuando se intenta resolver una cuestión que no depende de él. Una fecha de publicación puede acabar formando parte del mínimo de confianza y limitar la puntuación del registro. Si el generador del cuestionario lo excluye por tratarse de información administrativa, la incertidumbre permanecerá aunque el usuario responda a todas las preguntas disponibles.

Esto sugiere separar la identificación de una obligación aplicable al solicitante de la evaluación de su cumplimiento. La primera pregunta sería si la evidencia plantea un requisito personal o del proyecto. Solo después tendría sentido buscar en el perfil los datos correspondientes. Para medir esta mejora convendría observar cuántas preguntas se formulan por cada condición resuelta y cuántos casos permanecen inciertos al agotar el cuestionario.

Algo parecido ocurre en la consulta documental. La aplicación verifica cada afirmación y conserva las que superan los controles. Si se descarta una excepción, la afirmación que queda puede haber perdido un matiz necesario. El aviso de respuesta parcial dirige al usuario al texto de la fuente. Una prueba específica podría combinar una fecha de cierre y su posible prórroga en dos afirmaciones distintas.

#pagebreak(weak: true)
== Sostenibilidad, ética y diversidad

*Modelos y consumo de recursos.* La ejecución local permitió separar las tareas por coste. EmbeddingGemma, con 300 millones de parámetros, codifica el catálogo. Las decisiones acotadas se delegan a D1 y la redacción de respuestas a LFM3. El modelo de mayor tamaño de la configuración, Qwen3.5 de cuatro mil millones de parámetros, interviene en la preparación del cuestionario fuera de la sesión. Al consultar una oportunidad se reutilizan los vectores de sus documentos y se limita el contexto recuperado.

El coste también depende del número de llamadas. En la ficha de cupones de estrategia de ACCIÓ, los 31 fragmentos seleccionados dieron lugar a 155 enunciados candidatos. Tras la deduplicación y el umbral inicial, el modelo evaluó la relevancia de 122 y se conservaron 19. En las trazas europeas, agrupar las entradas de la estrategia jerárquica elevó de 200 a 450 las decisiones y redujo en nueve los representantes finales. Para valorar el balance ambiental haría falta medir la energía por ficha, por consulta y por actualización del índice. Estos recuentos no permiten cuantificar emisiones evitadas.

*Acceso responsable.* Las reglas de `robots.txt` se consultan por origen. En la ingesta autonómica se dejaron al menos tres segundos entre descargas sucesivas de fichas y anexos de un mismo proceso. En el navegador general la pausa se aplica a las interacciones que cambian la página. Las cargas auxiliares y la concurrencia de sesiones pueden sumar tráfico. Un despliegue compartido debería coordinar el ritmo por dominio e interrumpir las visitas cuando el servidor indique saturación.

*Diversidad lingüística.* Un modelo multilingüe permite comparar el texto original de una ficha con una consulta en otra lengua. Conservar el pasaje original ayuda a comprobar matices que una traducción podría alterar. Esta ventaja depende de que se recupere el texto adecuado y de que el solicitante pueda interpretarlo. En SPRI se localizaron catorce de los veinticuatro objetivos en primera posición, pero ninguno de los seis pasajes elegidos llegó al extractor por la ruta HTML. La forma de organizar las fichas y la lengua del portal varían a la vez. La arquitectura permite configurar por separado los modelos de decisión, representación y generación, así como los servicios que los ejecutan. Esta independencia facilita comparar alternativas con mejor cobertura del catalán y el euskera, siempre que admitan las interfaces y capacidades necesarias para cada tarea. Si se cambia el modelo de representación, también debe regenerarse el índice para mantener compatibles los vectores.

Los modelos compactos también permiten explorar un ajuste específico con ejemplos anotados en estas lenguas. Técnicas como QLoRA reducen la memoria necesaria mediante cuantización y adaptadores @dettmers2023qlora. Según el modelo, la longitud de los textos y la memoria disponible, este ajuste podría realizarse en una GPU de consumo. La mejora debe comprobarse con convocatorias y perfiles independientes de los utilizados para entrenar. En este trabajo no se ha realizado ese ajuste ni se ha medido su coste.

#pagebreak(weak: true)
*Decisiones y privacidad.* La interfaz muestra los requisitos pendientes para que el solicitante pueda comprobarlos en la fuente. Las respuestas se conservan en la sesión y se envían a los servicios de inferencia configurados. Conviene informar de estos destinatarios y evitar datos sensibles innecesarios.

== Limitaciones y amenazas a la validez

*Cobertura y vigencia.* Los recorridos guardados documentan estructuras observadas en tres portales. La prueba de paginación utiliza páginas controladas y la evaluación documental se concentra en material europeo. Queda por medir la estabilidad de los recorridos ante rediseños y el descubrimiento autónomo de colecciones en CDTI y SPRI. La búsqueda de Funding Agent consulta el catálogo disponible sin excluir automáticamente convocatorias cerradas ni volver a clasificar los tipos de registro. La vigencia y las bases completas deben comprobarse en la publicación oficial.

*Representación de las fuentes.* La extracción de PDF depende de la capa de texto disponible. Los documentos escaneados, las tablas complejas y las condiciones partidas entre páginas pueden perder información. Los enlaces a una página o sección facilitan la revisión, pero no identifican necesariamente un artículo concreto. Una condición omitida en la extracción tampoco participa en la evaluación del perfil. El estado de elegibilidad expresa una estimación a partir del contenido disponible y carece de carácter oficial.

*Validez experimental.* Los perfiles y las consultas se elaboraron conociendo las convocatorias de destino. Varias preguntas comparten resumen y varios registros repiten plantillas. El número de casos supera al de fuentes independientes. Los contrastes por idioma son descriptivos. En la comparación equilibrada, cada portal aporta dos perfiles y cuatro preguntas. El catalán y el euskera proceden de una sola fuente cada uno. La lengua, el tema y la forma de redactar las condiciones pueden explicar parte de las diferencias. Los tres registros europeos comparten documentos y dos producen selecciones idénticas. Las valoraciones de utilidad proceden de una muestra exploratoria de diferencias y el archivo de valoraciones individuales original no acompaña a las trazas. La validación ampliada mide volumen, coincidencia y coste lógico. Falta una anotación independiente y exhaustiva para decidir qué estrategia documental ofrece mayor precisión y cobertura.

*Inferencia y generalización.* Las puntuaciones de los modelos se utilizan para tomar decisiones con umbrales configurados. Su calibración queda pendiente. Las trazas europeas corresponden a una revisión anterior. Las cachés compartidas impiden atribuir directamente los tiempos de red a cada alternativa. El número de decisiones permite analizar carga lógica, pero hace falta medir consumo energético, latencia y coste por separado.

*Evaluación de uso.* El banco evalúa condiciones y respuestas sobre pasajes concretos. Queda por medir la calidad de la ordenación con perfiles reales y la fidelidad de respuestas que combinan varios anexos. Para saber si la aplicación ahorra tiempo y mejora la selección habría que comparar sesiones con y sin asistencia mediante juicios de relevancia independientes.
