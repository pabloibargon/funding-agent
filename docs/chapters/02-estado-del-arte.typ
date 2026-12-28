= Estado del arte <estado>

Automatizar la búsqueda de ayudas exige decidir cómo navegar por un portal, qué partes de sus documentos conservar y cómo comprobar que una respuesta se apoya en ellas. Estas decisiones conectan tres líneas de investigación que suelen evaluarse por separado.

== Del rastreo web a la navegación mediante agentes

Un extractor escrito para un portal conocido puede localizar las filas de una tabla mediante una consulta al árbol de elementos de la página, el DOM. Si el mismo portal pasa a cargar el listado tras una interacción, el problema incluye también identificar la acción que lo hace visible y reconocer cuándo ha terminado la actualización. El estado del navegador pasa a formar parte de los datos de entrada.

Mind2Web plantea el aprendizaje de acciones sobre páginas reales y reúne más de 2000 tareas de 137 sitios distribuidos en 31 dominios @deng2023mind2web. La diversidad de interfaces permite estudiar la transferencia entre sitios y la dificultad de seleccionar el elemento correcto en páginas extensas. El interés de este planteamiento para la vigilancia de ayudas reside en la separación entre la identificación de candidatos y la elección de una acción.

Online-Mind2Web amplía esta línea con 300 tareas en 136 sitios abiertos y evalúa si la ejecución alcanza el objetivo en la web en vivo @xue2025onlinemind2web. Frente a la coincidencia con una acción anotada, el éxito de la tarea permite admitir rutas alternativas. En el rastreo periódico también interesa medir cuántas fichas del listado se recuperan y qué ocurre cuando un recorrido guardado deja de funcionar.

Los listados de convocatorias ofrecen una ventaja para el rastreo periódico, ya que el patrón que permite reconocer una tarjeta suele repetirse en decenas de entradas. Si el agente conserva la forma de localizar esas tarjetas, puede aplicarla de nuevo al pasar de página. Para valorar si el recorrido funciona interesa comprobar que recupera la colección completa en el orden de publicación y que deja fuera los elementos vecinos.

== Coordinación y control de la ejecución

ReAct intercala razonamiento y acciones para que las observaciones obtenidas en el entorno influyan en los pasos posteriores @yao2023react. En un navegador, observar el resultado de pulsar un control permite distinguir entre un cambio de página, la expansión de una sección y una acción que no ha producido efecto visible. El historial sirve para evitar que el agente insista en una opción que ya ha fallado.

Wang y colaboradores sitúan la memoria y la planificación entre los componentes de los agentes basados en modelos de lenguaje @wang2024agentsurvey. En Reflexion, por ejemplo, el agente orienta sus decisiones futuras mediante observaciones que redacta a partir de los resultados de intentos anteriores @shinn2023reflexion. Crawlstr conserva esa experiencia en forma de un recorrido de acciones y selectores que puede volver a ejecutar mientras el portal supere las comprobaciones del navegador.

En un sistema multiagente hay que decidir además qué información comparten los participantes y quién controla el paso de una tarea a otra. Entre las dimensiones que distinguen Tran y colaboradores @tran2025 figuran la estructura de coordinación, la estrategia de colaboración y los papeles de los participantes. Con un coordinador central es posible asignar acciones específicas a cada agente y fijar de antemano el orden en que intervienen.

En Crawlstr, los agentes se ocupan sucesivamente de resolver los avisos de consentimiento, localizar la colección y descubrir la paginación. Mientras que para dar por resuelto un aviso basta con comprobar que la página es accesible, para validar la paginación hay que comparar dos estados del listado. El navegador dispone de esa información en ambos casos, aunque el diseñador debe especificar qué resultado permite pasar de una tarea a la siguiente.

== Lectura de documentos y estructura de página

La unidad visual de un requisito puede ser una línea de texto, una celda o la intersección entre un encabezado y una columna. En una tabla con las filas «pequeña empresa» y «gran empresa» y las columnas «investigación» y «desarrollo», cada porcentaje está definido por dos coordenadas. Una secuencia que conserve todos los números y pierda la relación con las cabeceras será insuficiente para decidir cuál corresponde a un proyecto.

LayoutLMv3 utiliza información textual y visual, con objetivos de preentrenamiento que enmascaran palabras y partes de la imagen y relacionan ambas modalidades @huang2022layoutlmv3. Nougat aborda la lectura de artículos científicos como una transformación de imágenes de página a una representación con marcas estructurales @blecher2023nougat. Ambos enfoques muestran que recuperar la organización de una página puede ser una tarea de aprendizaje en sí misma.

También se puede aprovechar la estructura que ofrece cada formato. El HTML conserva encabezados y enlaces, el DOCX permite distinguir los párrafos de las filas de una tabla y, en un PDF con texto extraíble, la página ofrece una referencia estable para volver a la fuente. Desde el punto de vista de la auditoría, la ventaja es que se puede guardar esa referencia antes de pedir a un modelo que interprete el contenido.

== Lenguaje administrativo y extracción guiada por esquemas

La interpretación de una condición depende de su alcance. «Podrán participar las universidades» y «las universidades podrán participar únicamente como socias» comparten la entidad principal, pero difieren en las funciones admitidas. La segunda frase contiene una restricción que se pierde si el extractor devuelve únicamente el tipo de institución.

Los resultados de la familia LEGAL-BERT sobre la adaptación de modelos de lenguaje al ámbito jurídico invitan a comparar estrategias de especialización según el corpus y la tarea de destino @chalkidis2020legalbert. Incluso dentro de la financiación pública, la forma de nombrar al beneficiario, describir una acción o expresar un plazo varía de una fuente y una lengua a otra.

GLiNER permite variar los campos que se buscan al identificar segmentos del texto a partir de las etiquetas que recibe el modelo @zaratiana2024gliner. GLiNER2 extiende este planteamiento a la clasificación y la extracción estructurada mediante esquemas @gliner2. En un portal de financiación, esta flexibilidad permite proponer campos a partir de unas pocas fichas y comprobar su utilidad en otras de la misma fuente.

Una fecha aislada puede bastar para construir un índice, pero saber si corresponde a la apertura o al cierre del plazo exige leer qué se dice de ella. Por eso este trabajo evalúa por separado la localización de valores, delimitados por sus posiciones de inicio y fin, y la extracción de enunciados que conservan el sujeto, la acción, las condiciones y las posibles excepciones.

== Recuperación de información y recomendación de ayudas

Los modelos de recuperación léxica de la familia BM25 combinan la frecuencia de los términos, su capacidad discriminativa y la longitud del documento @robertson2009bm25. En un archivo de convocatorias, un código de programa o una denominación administrativa precisa son ejemplos de consultas en las que la coincidencia literal puede ser muy informativa.

Las representaciones vectoriales permiten comparar formulaciones con escaso vocabulario común. Sentence-BERT ilustra cómo codificar por separado oraciones que después se comparan mediante una medida como el coseno @sbert. La separación permite calcular de antemano los vectores del catálogo y reutilizarlos para nuevas consultas. En una búsqueda sobre movilidad, la expresión «acercar libros a pueblos aislados» puede así relacionarse con un texto sobre bibliotecas itinerantes.

Cuando el solicitante incluye en su consulta tanto un identificador como una descripción libre del proyecto, puede ser útil combinar las posiciones que asignan ambos métodos. La fusión por rango recíproco, por ejemplo, da a cada documento una contribución menor cuanto más abajo aparece en cada lista @cormack2009rrf. El prototipo emplea la búsqueda vectorial y los experimentos la comparan con la léxica, además de estudiar cómo influyen los enlaces en la selección de documentos.

La recomendación de financiación introduce el perfil de la entidad en la búsqueda. Zhu y colaboradores @zhu2023 relacionan publicaciones científicas con anuncios de financiación de los institutos nacionales de salud estadounidenses (NIH). Su propuesta agrupa la producción de un investigador por líneas de trabajo e incorpora la actualidad de las publicaciones al combinar las recomendaciones. La evaluación interna usa los vínculos entre anuncios y publicaciones, mientras que la externa recoge valoraciones de investigadores para calcular la precisión entre las primeras recomendaciones. El historial científico ofrece una señal de interés para investigadores con producción previa.

Si una empresa quiere iniciar una línea de trabajo alejada de sus actividades anteriores, la descripción del proyecto puede revelar intereses difíciles de deducir de su historial. Aun así, para saber si puede optar a la ayuda habrá que preguntarle por aspectos concretos como la composición del consorcio. De ahí que el prototipo combine la búsqueda por contenido con preguntas sobre los requisitos de participación.

== Generación aumentada por recuperación y citas

La generación aumentada por recuperación (RAG, por sus siglas en inglés) incorpora información de una colección externa al proceso de generación. La revisión de Gao y colaboradores organiza las variantes de RAG según la recuperación, el uso del contexto y la generación @gao2023ragsurvey. La formulación de Lewis y colaboradores @lewis2020rag combina memoria paramétrica y recuperación de pasajes para tareas intensivas en conocimiento. En la búsqueda de financiación, la colección puede actualizarse cuando se publica una nueva versión de una convocatoria y el pasaje recuperado puede mostrarse junto a la respuesta.

Para responder a una consulta sobre las tendencias de un programa plurianual habría que sintetizar información dispersa en numerosos documentos. GraphRAG aborda preguntas de este alcance mediante un grafo de entidades y resúmenes de comunidades @edge2024graphrag. Cuando el solicitante pregunta qué gastos admite una convocatoria concreta, en cambio, conviene acotar la búsqueda a la ficha elegida y a sus documentos vinculados.

Mind2Web 2 estudia la búsqueda y síntesis en la web en vivo mediante 130 tareas y evalúa la corrección de las respuestas y la atribución de fuentes @gou2025mind2web2. Su ámbito permite reunir información de sitios distintos. En el prototipo de financiación, la consulta parte de una convocatoria seleccionada y el conjunto de fuentes queda delimitado por esa ficha y sus anexos.

Para valorar el respaldo documental de una respuesta, Gao y colaboradores @gao2023 estudian tanto la corrección de las citas como la cobertura de las afirmaciones. En el caso de las ayudas, incluso una cita literal puede inducir a error si se omite la frase que restringe una regla a determinadas modalidades. Por eso, una vez comprobado que las palabras figuran en la fuente, queda por determinar si justifican la afirmación con todos sus matices.

RAGAs distingue la calidad del contexto, la fidelidad y la pertinencia de la respuesta @es2023ragas. Para evaluar la abstención, el banco de consulta distingue las preguntas con respaldo de las que carecen de él.

== Comparación de trabajos y posición del prototipo

La @comparacion-trabajos sitúa cada etapa del prototipo en relación con los trabajos revisados e indica qué se obtiene y cómo se evalúa en cada uno. Las diferencias entre tareas y bancos de prueba limitan la comparación directa de las métricas.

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

Al integrar estas etapas en un mismo prototipo se puede seguir el recorrido de la información hasta el solicitante e identificar dónde se pierde. Cada vez que se reutiliza el recorrido de un portal, las fichas recuperadas conservan el vínculo con los anexos que se podrán consultar al responder. El perfil declarado interviene en la ordenación, aunque la falta de algún dato puede dejar pendiente la valoración de un requisito.
