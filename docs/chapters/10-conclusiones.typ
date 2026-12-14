= Conclusiones y trabajo futuro

El resultado del trabajo es un prototipo que conserva el recorrido entre una oportunidad publicada, los pasajes utilizados para interpretarla y las decisiones que ve el solicitante. Crawlstr construye el catálogo y mantiene las referencias documentales. Funding Agent transforma parte de esas referencias en preguntas sobre el proyecto y permite inspeccionar las condiciones que intervienen en cada recomendación.

== Respuesta a las preguntas de investigación

*PI1. Arquitectura modular y adaptación a portales.* La combinación del árbol de accesibilidad y la verificación de los miembros en el navegador permite transformar una selección semántica en un localizador reutilizable sin programar un adaptador específico para cada portal. Las pruebas muestran que el localizador puede recuperar registros nuevos después de una recarga y rechazar selecciones del mismo tamaño con miembros u orden incorrectos. Para paginar, el cambio de contenido proporciona una observación con la que comprobar el avance. Estas pruebas no miden la resiliencia frente a una serie de rediseños reales ni demuestran cobertura de todos los portales previstos en la propuesta.

*PI2. Fragmentación, recuperación y criterios de elegibilidad.* Los bloques de texto y los números de página permiten comprobar el origen de cada requisito. Al comparar las seis fuentes sobre el catálogo completo, la búsqueda vectorial situó el objetivo en primer lugar en 43 de 72 ocasiones y BM25 en 19. Cuando se entregó directamente el pasaje al extractor, los bloques iniciales conservaron las 31 oraciones pertinentes. El filtrado descartó siete, entre ellas las seis de SPRI. Conviene medir por separado la selección de pasajes y la decisión de conservar cada evidencia.

*PI3. Consulta RAG y trazabilidad.* El sistema se abstuvo en siete de las ocho preguntas sin respaldo del banco inicial y en diez de las doce de la comparación por fuente. En esta última, una respuesta invirtió el sentido de un umbral pese a citar el pasaje correcto. La trazabilidad permitió identificar el error. La verificación automática de la cita y su contenido resultó insuficiente para evitarlo.

La valoración de elegibilidad acertó en 24 de 48 casos tanto en el banco británico como en la comparación de seis fuentes. En ambos se confundieron los doce textos sin requisito con condiciones pendientes. La ponderación híbrida desplazó tres referencias al segundo puesto en el primer ensayo y mantuvo las doce en cabeza en el segundo. La coincidencia entre el perfil y el tema de la ficha facilita ambas pruebas.

#pagebreak(weak: true)
== Balance del trabajo

*Objetivos.* Se ha recorrido el proceso completo desde la adquisición de fichas hasta la consulta con citas. Los resultados son desiguales. La recuperación de las 48 consultas iniciales en un banco reducido hacía esperar una selección casi perfecta. Al incorporar más candidatas y nuevas lenguas, el primer puesto se alcanzó en 73 de 96 búsquedas. También resultó significativo que la valoración de requisitos desplazara tres objetivos que ya ocupaban el primer lugar. Localizar un texto y decidir sobre un solicitante requieren pruebas diferentes.

*Planificación y método.* Se conservaron los hitos de construcción del catálogo, recomendación y consulta. Cambió la estrategia de integración. El acceso al CDTI quedó fuera del ensayo por la presencia de un CAPTCHA. Para ACCIÓ y SPRI se introdujeron directamente las direcciones de las fichas. Esta decisión permitió estudiar el procesamiento multilingüe sin atribuir al agente un descubrimiento automático que no se había probado. La planificación inicial de 300 horas sirve como referencia de alcance. No se dispone de un registro horario que permita estimar la desviación real por tarea.

La comparación de predicciones guardadas permitió localizar errores del propio método de evaluación. Un ejemplo es la equivalencia ausente entre dos nombres de la fecha de cierre. Otro es la discrepancia entre vectores antiguos y actuales de idéntica dimensión. El segundo caso aconseja registrar la versión del modelo y el tratamiento del texto junto a cada índice, y recalcular los vectores incompatibles antes de utilizar el catálogo en producción.

*Impactos.* La inferencia local con modelos compactos y la reutilización de resultados hicieron posible ejecutar los ensayos en CPU. El coste de regenerar el índice muestra que la eficiencia depende también de la compatibilidad de las versiones. No se midió el ahorro energético. Las reglas de acceso y las pausas limitaron las visitas automatizadas, aunque falta medir su impacto en los servidores. Las consultas multilingües permitieron encontrar fichas en otra lengua y revelaron diferencias que conviene vigilar antes de ampliar el servicio.

La hipótesis sobre el ahorro de tiempo del solicitante sigue abierta. Los ensayos miden posiciones, decisiones y evidencia disponible. Falta comparar la calidad de la selección y el tiempo empleado por personas que resuelvan la misma tarea con y sin asistencia.

#pagebreak(weak: true)
== Prioridades de continuidad

La primera prioridad es construir un conjunto de evaluación con convocatorias completas y perfiles de entidades. La anotación debería indicar qué requisitos afectan al solicitante, qué pasajes los justifican y qué hechos faltan para decidir. Una segunda persona revisaría los casos dudosos y resolvería las discrepancias con criterios escritos. La separación entre desarrollo y prueba se haría por familias de documentos y por fecha de publicación.

Otra línea de trabajo consiste en comparar modelos multilingües compatibles con las interfaces del sistema y ajustar modelos compactos con ejemplos de catalán y euskera. Un ajuste mediante adaptadores podría ser viable en una GPU de consumo. Su coste y su efecto sobre la recuperación, la extracción y la interpretación de requisitos deberían medirse con datos de prueba independientes.

La segunda prioridad es mejorar la representación de requisitos. Para plazos e intensidades convendría extraer relaciones entre conceptos, por ejemplo, la asociación de una fecha con una fase y de un porcentaje con una categoría de gasto. En paralelo, se podría ensayar una recuperación que combine término literal, similitud vectorial y sección de procedencia. La comparación mantendría fijo el número de pasajes y mediría los hechos útiles por decisión de inferencia.

La tercera prioridad es evaluar la aplicación como herramienta de trabajo. Un estudio cruzado podría asignar a cada participante dos tareas comparables, una con búsqueda manual y otra con asistencia, alternando el orden entre participantes. Se registrarían el tiempo hasta obtener una lista justificada, las oportunidades pertinentes omitidas, las recomendaciones incompatibles y las citas consultadas. Con esa evidencia podría contrastarse la hipótesis inicial en la actividad para la que se diseñó el sistema.

La cooperativa del ejemplo inicial permite concretar el criterio de éxito. La herramienta debería ayudarle a distinguir la compra de sensores de un proyecto en consorcio, mostrarle dónde se exige la participación de una universidad y preguntarle qué papel desempeñaría. Si la entidad puede tomar esa decisión conociendo el fundamento de cada alternativa, la búsqueda habrá producido algo más útil que una lista de documentos relacionados con el agua.
