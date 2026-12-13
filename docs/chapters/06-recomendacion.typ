#import "../assets/figuras.typ": diagrama
= Recomendación y consulta

== Del catálogo al cuestionario

Una condición como «la entidad debe tener sede en la región» admite una pregunta que sirve también para otras convocatorias con requisitos territoriales diferentes. Preguntar dónde está establecida la entidad permite contrastar su respuesta con todas ellas. Funding Agent prepara estas preguntas antes de abrir la aplicación y conserva qué enunciados motivaron cada una.

Cada condición se identifica mediante la huella SHA-256 de una representación ordenada del identificador del registro y del grupo de evidencia completo. La posición que ocupa una condición en una lista puede cambiar al actualizar la ficha. Al utilizar el contenido como parte de la identidad se evita que una pregunta se reasigne por posición a una obligación distinta.

La construcción del cuestionario reúne primero las condiciones con texto idéntico y calcula un vector para cada texto distinto. Después aplica agrupamiento jerárquico aglomerativo por enlace medio. La distancia entre dos grupos es la media de las distancias coseno entre sus elementos. El umbral de corte es 0,35. Tras agrupar se recuperan las referencias originales, de modo que un texto compartido por varias oportunidades sigue contando para todas ellas.

El generador recibe lotes de hasta dieciséis enunciados con un presupuesto de 6000 caracteres por lote. Se le pide que formule preguntas neutrales sobre hechos de la entidad o del proyecto y que indique los índices de las condiciones que ayuda a resolver cada pregunta. Una fecha de cierre de la convocatoria, por ejemplo, debería resolverse consultando la fuente. La aplicación valida los índices, descarta como inválidas las respuestas de estructura incorrecta y reúne preguntas equivalentes tras normalizar mayúsculas y el signo de interrogación final.

El cuestionario se sustituye en una transacción en el esquema `funding`. Una tabla conserva las condiciones, otra las preguntas y una tercera la relación de muchos a muchos entre ambas. La cobertura de una pregunta se define como el número de registros distintos a los que está vinculada. Contar registros evita que una ayuda con numerosos enunciados repetidos determine por sí sola el orden de las preguntas iniciales.

== Recuperación y evaluación del perfil

La interfaz de Streamlit solicita una descripción de la entidad, sus proyectos e intereses. Junto al área de texto aparecen hasta doce preguntas ordenadas por cobertura. Las respuestas vacías quedan fuera del perfil que se envía al modelo. La búsqueda inicial utiliza el vector de la descripción y recupera hasta cien resúmenes por distancia coseno. Las respuestas al cuestionario intervienen después, al evaluar las condiciones.

Por cada candidato se construye una tarea de decisión para cada condición. El modelo recibe los hechos aportados por el solicitante, la evidencia objetivo y el texto de las demás condiciones como contexto. Este último elemento permite considerar vías alternativas y excepciones. El grupo de menciones cubiertas acompaña al representante. Las evaluaciones se distribuyen entre un máximo de ocho hilos de trabajo.

#figure(table(
  columns: (1fr, 2.25fr),
  table.header([Estado], [Interpretación para una condición]),
  [Cumplida], [Los hechos aportados satisfacen la regla aplicable.],
  [Incumplida], [Existe una incompatibilidad concluyente con un requisito obligatorio, consideradas las alternativas disponibles.],
  [No aplicable], [La regla corresponde a otro supuesto o el enunciado carece de requisitos para el solicitante.],
  [Indeterminada], [Faltan datos de la entidad o contexto para decidir.],
), caption: [Estados que utiliza Funding Agent al contrastar cada condición.])

La alternativa con mayor puntuación se adopta cuando alcanza 0,70. Por debajo de ese umbral se asigna el estado indeterminado. El sistema mantiene así una diferencia entre una incompatibilidad explícita y la ausencia de información. En el ejemplo de la cooperativa, desconocer quién coordinará el consorcio deja una cuestión abierta. Saber que la entidad acudirá sola puede resolverla si la convocatoria exige expresamente una agrupación.

== Agregación y ordenación

Para cada condición $i$ se suman las puntuaciones de cumplimiento y de inaplicabilidad. La menor de esas sumas expresa el apoyo que recibe la condición más débil del conjunto $I$.

$ m = min_(i in I) (p_i ("cumplida") + p_i ("no aplicable")). $

La agregación sigue un orden de prioridad. Un incumplimiento concluyente basta para marcar el registro como incompatible, con componente de elegibilidad $E=0$. Si no se extrajo ninguna condición, el registro queda incierto y también recibe $E=0$. Si existe alguna condición indeterminada o todas son inaplicables, el estado es incierto y $E=min(m,0.5)$. En los demás casos el resultado es aparentemente elegible y $E=m$.

Sea $d$ la distancia coseno del resumen al perfil y $w$ el peso de elegibilidad. La puntuación de ordenación es

$ A = max(0, min(1,1-d/2)), quad S = (1-w) A + w E. $

En la configuración estudiada $w=0.25$. Los empates se resuelven por identificador ascendente. La interfaz oculta las incompatibilidades después de la evaluación, conservando internamente los candidatos originales para futuras revisiones.

#figure(table(
  columns: (1.3fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Candidato], [Distancia], [Afinidad], [Mínimo], [Elegibilidad], [Total]),
  [A · Incierto], [0,20], [0,90], [0,70], [0,50], [0,800],
  [B · Admisible según el perfil], [0,40], [0,80], [0,92], [0,92], [0,830],
), caption: [Ejemplo controlado de cambio de orden por el componente de elegibilidad.])

En A la alternativa más probable obtiene 0,69, a pesar de que la suma favorable llega a 0,70. Por ello se aplica el límite de 0,50. B queda por delante al combinar ambas señales. La diferencia entre sus puntuaciones, expresada en función del peso, es $S_B - S_A = -0.10 + 0.52 w$. El orden se invierte al superar un peso aproximado de 0,192. El ejemplo muestra cuánto depende la interpretación de una posición del valor elegido para ese parámetro.

== Preguntas de seguimiento

Tras la primera búsqueda se identifican las condiciones indeterminadas de los registros inciertos. Cada pregunta pendiente se puntúa por el número de registros distintos de ese conjunto que podría aclarar. En caso de empate se prefiere la de mayor cobertura general y, después, la de menor identificador. Se muestran hasta cinco preguntas por ronda y se registran como intentadas también las que el usuario deja en blanco.

Al recibir alguna respuesta nueva, la aplicación vuelve a evaluar el conjunto recuperado al inicio, incluidas las oportunidades que antes quedaron ocultas. Esto permite corregir una interpretación anterior si el solicitante aporta una excepción. Para cambiar el conjunto de candidatos se realiza una nueva búsqueda con la descripción actualizada. Las dos interacciones corresponden a necesidades diferentes del usuario, precisar hechos sobre un proyecto o redefinir el proyecto que quiere financiar.

== Consulta con citas verificables

Una vez seleccionada una oportunidad, se pueden examinar sus condiciones y abrir una consulta documental. El almacén conserva el resumen del registro seleccionado y ordena por similitud los fragmentos HTML y los documentos vinculados exclusivamente a ese registro. Los documentos compartidos por varios registros se excluyen, pues el enlace no permite determinar qué disposiciones concretas se aplican. Se recuperan hasta seis pasajes. Cada uno recibe un identificador de cita que permite reconstruir la fuente sin pedir al generador que escriba una URL.

#diagrama("consulta", [Secuencia de recuperación, generación de afirmaciones, validación de citas y decisión de responder o abstenerse.]) <consulta>

El generador recibe el texto de la pregunta y los pasajes identificados. La estructura de salida contiene una lista de afirmaciones y una indicación de si la respuesta es completa. Cada afirmación debe incluir su texto, el identificador de un pasaje y una cita literal contigua. Si la estructura es inválida o no queda ninguna afirmación respaldada, la interfaz comunica que la evidencia verificada es insuficiente.

El primer control por afirmación comprueba que la cita y la afirmación contienen texto, que el identificador existe y que la cita aparece en el pasaje, admitiendo diferencias de espacio en blanco. Se conserva el fragmento original. El segundo presenta al modelo de decisión la oportunidad, la pregunta, la afirmación, la cita y el contexto. El apoyo debe alcanzar 0,70 y superar la puntuación de falta de respaldo; también se exige que la evidencia sea aplicable a la oportunidad. Se descartan las afirmaciones no respaldadas individualmente y se advierte cuando la respuesta es parcial. La exclusividad del enlace y el control semántico no garantizan por sí solos la aplicabilidad.

Para un PDF, la dirección se reconstruye con un fragmento de página. Para una sección HTML se añade el ancla si existe. En los demás casos se conserva la dirección de origen. El usuario puede desplegar el texto citado y seguir el enlace. El historial se separa por oportunidad; se utilizan hasta tres turnos anteriores para reformular preguntas dependientes del contexto antes de recuperar los pasajes. El historial no se utiliza como evidencia documental.
