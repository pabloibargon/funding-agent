= Estado del arte <estado>

Automatizar la búsqueda de ayudas exige decidir cómo navegar por un portal, qué partes de sus documentos conservar y cómo comprobar que una respuesta se apoya en ellas. Estas decisiones conectan tres líneas de investigación que suelen evaluarse por separado.

== Del rastreo web a la navegación mediante agentes

Un extractor escrito para un portal conocido puede localizar las filas de una tabla mediante una consulta al árbol de elementos de la página, el DOM. Si el mismo portal pasa a cargar el listado tras una interacción, el problema incluye también identificar la acción que lo hace visible y reconocer cuándo ha terminado la actualización. El estado del navegador pasa a formar parte de los datos de entrada.

Mind2Web plantea el aprendizaje de acciones sobre páginas reales y reúne más de dos mil tareas de 137 sitios distribuidos en 31 dominios @deng2023mind2web. La diversidad de interfaces permite estudiar la transferencia entre sitios y la dificultad de seleccionar el elemento correcto en páginas extensas. El interés de este planteamiento para la vigilancia de ayudas reside en la separación entre la identificación de candidatos y la elección de una acción.

Online-Mind2Web amplía esta línea con 300 tareas en 136 sitios abiertos y evalúa si la ejecución alcanza el objetivo en la web en vivo @xue2025onlinemind2web. Frente a la coincidencia con una acción anotada, el éxito de la tarea permite admitir rutas alternativas. En el rastreo periódico también interesa medir cuántas fichas del listado se recuperan y qué ocurre cuando un recorrido guardado deja de funcionar.

En un listado de convocatorias existe una regularidad adicional. Cuando se encuentra un patrón de tarjeta o fila, es probable que sirva para varias decenas de entradas. Una decisión de navegación puede amortizarse si se conserva el modo de localizar la colección y se vuelve a ejecutar sobre el siguiente estado de la página. El criterio de éxito cambia entonces de escala. Además de localizar un elemento, importa seleccionar todos los miembros de la colección, en orden y sin incorporar elementos vecinos.

== Coordinación y control de la ejecución

ReAct intercala razonamiento y acciones para que las observaciones obtenidas en el entorno influyan en los pasos posteriores @yao2023react. En un navegador, observar el resultado de pulsar un control permite distinguir entre un cambio de página, la expansión de una sección y una acción que no ha producido efecto visible. El historial sirve para evitar que el agente insista en una opción que ya ha fallado.

Reflexion incorpora una memoria de observaciones redactadas a partir de los resultados de intentos anteriores @shinn2023reflexion. Estas reflexiones orientan las decisiones de los intentos siguientes. En Crawlstr se guarda un recorrido ejecutable, con acciones y selectores. Su reutilización depende de que el portal siga satisfaciendo las comprobaciones del navegador. La revisión de Wang y colaboradores sitúa la memoria y la planificación entre los componentes de los agentes basados en modelos de lenguaje @wang2024agentsurvey.

La organización multiagente añade otra decisión. Hay que determinar qué información comparte cada participante y quién controla el paso de una tarea a otra. La revisión de Tran y colaboradores @tran2025 distingue, entre otras dimensiones, la estructura de coordinación, la estrategia de colaboración y los papeles de los participantes. Un sistema con un coordinador central puede especializar las acciones disponibles para cada papel y mantener una secuencia conocida de ejecución.

En este trabajo, resolver un aviso de consentimiento, buscar una colección y descubrir la paginación son objetivos sucesivos. Durante la primera tarea interesa saber si la página es accesible. Durante la última se necesita comparar dos estados del listado. Al separar los papeles se puede comprobar el resultado de cada transición mediante información que ya posee el navegador. El coste de esta elección es la necesidad de definir explícitamente las condiciones de entrega entre agentes.

== Lectura de documentos y estructura de página

La unidad visual de un requisito puede ser una línea de texto, una celda o la intersección entre un encabezado y una columna. En una tabla con las filas «pequeña empresa» y «gran empresa» y las columnas «investigación» y «desarrollo», cada porcentaje está definido por dos coordenadas. Una secuencia que conserve todos los números y pierda la relación con las cabeceras será insuficiente para decidir cuál corresponde a un proyecto.

LayoutLMv3 utiliza información textual y visual, con objetivos de preentrenamiento que enmascaran palabras y partes de la imagen y relacionan ambas modalidades @huang2022layoutlmv3. Nougat aborda la lectura de artículos científicos como una transformación de imágenes de página a una representación con marcas estructurales @blecher2023nougat. Ambos enfoques muestran que recuperar la organización de una página puede ser una tarea de aprendizaje en sí misma.

Otra posibilidad es aprovechar la estructura que ofrece cada formato. En HTML se pueden conservar los encabezados y los enlaces. En un PDF con texto extraíble, la página es una unidad estable para volver a la fuente. En DOCX se puede recorrer el cuerpo y distinguir párrafos de filas de tabla. Esta estrategia tiene una ventaja para la auditoría. La referencia que acompaña al texto procede del propio documento y puede almacenarse antes de realizar inferencias sobre su contenido.

== Lenguaje administrativo y extracción guiada por esquemas

La interpretación de una condición depende de su alcance. «Podrán participar las universidades» y «las universidades podrán participar únicamente como socias» comparten la entidad principal, pero difieren en las funciones admitidas. La segunda frase contiene una restricción que se pierde si el extractor devuelve únicamente el tipo de institución.

La familia LEGAL-BERT investigó cómo adaptar modelos de lenguaje al vocabulario y las tareas del ámbito jurídico. Sus resultados motivan la comparación entre estrategias de especialización en función del corpus y de la tarea de destino @chalkidis2020legalbert. En financiación pública también existe variación dentro de un mismo dominio. El nombre del beneficiario, la descripción de una acción y la forma de expresar el plazo dependen de la fuente y del idioma.

GLiNER formula el reconocimiento de entidades mediante etiquetas proporcionadas al modelo y segmentos del texto de entrada @zaratiana2024gliner. Esta formulación permite variar el repertorio de campos. GLiNER2 amplía el planteamiento a tareas de clasificación y extracción estructurada dirigidas por esquemas @gliner2. Para una colección de fichas, esta flexibilidad abre la posibilidad de proponer campos a partir de ejemplos de la propia fuente y contrastar su utilidad en otros registros.

Conviene distinguir dos niveles de extracción. El primero localiza un valor y sus posiciones de inicio y fin. El segundo conserva un enunciado que puede incluir sujeto, acción, condición y excepción. Una fecha aislada resulta útil para construir un índice. Para contestar si se trata de la apertura o del cierre del plazo interesa recuperar también el predicado. En la evaluación de este trabajo se utilizan referencias distintas para cada nivel.

== Recuperación de información y recomendación de ayudas

Los modelos de recuperación léxica de la familia BM25 combinan la frecuencia de los términos, su capacidad discriminativa y la longitud del documento @robertson2009bm25. En un archivo de convocatorias, un código de programa o una denominación administrativa precisa son ejemplos de consultas en las que la coincidencia literal puede ser muy informativa.

Las representaciones vectoriales permiten comparar formulaciones con escaso vocabulario común. Sentence-BERT ilustra cómo codificar por separado oraciones que después se comparan mediante una medida como el coseno @sbert. La separación permite calcular de antemano los vectores del catálogo y reutilizarlos para nuevas consultas. En una búsqueda sobre movilidad, la expresión «acercar libros a pueblos aislados» puede así relacionarse con un texto sobre bibliotecas itinerantes.

La combinación de recuperadores puede hacerse en el espacio de las posiciones. La fusión por rango recíproco asigna a un documento una contribución decreciente según el lugar que ocupa en cada lista @cormack2009rrf. Esta opción es especialmente interesante cuando una consulta combina un identificador literal con una descripción libre del proyecto. El prototipo utiliza la vía vectorial. Los experimentos contrastan sus resultados con una referencia léxica y estudian el papel de los enlaces en la selección de documentos.

La recomendación de financiación introduce el perfil de la entidad en la búsqueda. Zhu y colaboradores @zhu2023 relacionan publicaciones científicas con anuncios de financiación de los institutos nacionales de salud estadounidenses (NIH). Su propuesta agrupa la producción de un investigador por líneas de trabajo e incorpora la actualidad de las publicaciones al combinar las recomendaciones. La evaluación interna usa los vínculos entre anuncios y publicaciones, mientras que la externa recoge valoraciones de investigadores para calcular la precisión entre las primeras recomendaciones. El historial científico ofrece una señal de interés para investigadores con producción previa.

Una empresa que desea iniciar una nueva línea puede describir un proyecto alejado de sus actividades anteriores. En ese caso, la descripción expresa una intención que difícilmente se deduce de su historial. Además, hay requisitos que dependen de hechos concretos, como la composición del consorcio. De aquí se deriva la conveniencia de combinar una búsqueda por contenido con preguntas sobre los datos que permiten evaluar cada condición.

== Generación aumentada por recuperación y citas

La generación aumentada por recuperación (RAG, por sus siglas en inglés) incorpora información de una colección externa al proceso de generación. La revisión de Gao y colaboradores organiza las variantes de RAG según la recuperación, el uso del contexto y la generación @gao2023ragsurvey. La formulación de Lewis y colaboradores @lewis2020rag combina memoria paramétrica y recuperación de pasajes para tareas intensivas en conocimiento. En la búsqueda de financiación, la colección puede actualizarse cuando se publica una nueva versión de una convocatoria y el pasaje recuperado puede mostrarse junto a la respuesta.

El alcance de la búsqueda depende de la pregunta. Una consulta sobre tendencias en un programa plurianual exige sintetizar información distribuida entre numerosos documentos. GraphRAG construye un grafo de entidades y resúmenes de comunidades para abordar preguntas globales de este tipo @edge2024graphrag. Una pregunta sobre los gastos admisibles de una oportunidad ya seleccionada tiene una frontera más precisa. En ese caso importa acotar primero las fuentes a la ficha y a sus documentos vinculados.

Mind2Web 2 estudia la búsqueda y síntesis en la web en vivo mediante 130 tareas y evalúa la corrección de las respuestas y la atribución de fuentes @gou2025mind2web2. Su ámbito permite reunir información de sitios distintos. En el prototipo de financiación, la consulta parte de una convocatoria seleccionada y el conjunto de fuentes queda delimitado por esa ficha y sus anexos.

La existencia de una cita permite plantear dos comprobaciones. La primera es literal y determina si las palabras atribuidas a una fuente se encuentran en ella. La segunda es semántica y determina si esas palabras justifican la afirmación con todos sus matices. El trabajo sobre generación con citas de Gao y colaboradores @gao2023 analiza la corrección y la completitud del respaldo documental. Una cita puede ser auténtica y resultar insuficiente, por ejemplo, si se omite la frase que restringe una regla a determinadas modalidades.

RAGAs distingue la calidad del contexto, la fidelidad y la pertinencia de la respuesta @es2023ragas. Para evaluar la abstención, el banco de consulta distingue las preguntas con respaldo de las que carecen de él.

== Comparación de trabajos y posición del prototipo

La @comparacion-trabajos reúne trabajos que permiten situar cada etapa del prototipo. Se indica qué producto se obtiene y con qué criterio se evalúa. Las métricas se refieren a tareas y bancos distintos.

#figure(table(
  columns: (0.9fr, 1.15fr, 1.55fr, 1.25fr),
  inset: (x: 4pt, y: 4pt),
  table.header([Trabajo], [Fuentes], [Tarea y salida], [Evaluación]),
  [Mind2Web @deng2023mind2web], [Páginas y trayectorias anotadas], [Selección de elementos y acciones en el navegador], [Acierto por paso y por tarea],
  [Online-Mind2Web @xue2025onlinemind2web], [Sitios web en vivo], [Ejecución de tareas abiertas en el navegador], [Éxito de la tarea y acuerdo con evaluación humana],
  [LayoutLMv3 @huang2022layoutlmv3], [Documentos con texto y disposición visual], [Reconocimiento de campos y análisis de la página], [Métricas por tarea, como F1 en extracción],
  [Zhu et al. @zhu2023], [Anuncios del NIH y publicaciones científicas], [Ordenación de ayudas según el historial de investigación], [Precisión y exhaustividad en los primeros puestos y valoraciones de investigadores],
  [ALCE @gao2023], [Pasajes recuperados para preguntas abiertas], [Generación de respuestas con citas], [Corrección y completitud de las citas],
  [Mind2Web 2 @gou2025mind2web2], [Sitios web en vivo], [Búsqueda en varias fuentes y síntesis con citas], [Corrección y atribución mediante rúbricas por tarea],
  [*Este trabajo*], [Listados públicos, fichas y anexos], [Reutilización del recorrido, ordenación por perfil y consulta con evidencias], [Pruebas funcionales y medidas de extracción, recuperación, elegibilidad y consulta],
), caption: [Ámbito, salida y evaluación de los trabajos seleccionados.]) <comparacion-trabajos>

El prototipo integra decisiones que suelen evaluarse por separado. El recorrido de una colección se puede reutilizar en sucesivas ejecuciones. Los registros obtenidos conservan el vínculo entre la ficha y los anexos, que acota las fuentes de las respuestas. La ordenación tiene en cuenta el perfil declarado y la evaluación de requisitos puede quedar pendiente si faltan datos. Esta integración permite estudiar en qué etapa se pierde información y qué evidencia llega al solicitante.
