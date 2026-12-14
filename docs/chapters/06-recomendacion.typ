#import "../assets/figuras.typ": diagrama
= Recomendación y consulta

Funding Agent utiliza el catálogo y las evidencias extraídas para ayudar a una entidad a encontrar convocatorias relacionadas con su actividad. Antes de la búsqueda, prepara un cuestionario a partir de las condiciones de elegibilidad. Durante la sesión combina la descripción y las respuestas del solicitante con esas condiciones para recuperar, evaluar y ordenar oportunidades. La aplicación también permite formular preguntas sobre una convocatoria y consultar las fuentes que respaldan la respuesta.

== Generación del cuestionario

Las condiciones de elegibilidad describen requisitos de las convocatorias, pero no siempre indican qué información debe aportar una entidad para comprobarlos. La generación del cuestionario transforma esas condiciones en preguntas sobre hechos del solicitante o de su proyecto. Una misma respuesta puede servir para evaluar varias reglas: ante condiciones territoriales distintas, preguntar dónde está establecida la entidad permite contrastar su respuesta con cada una de ellas. El cuestionario se prepara antes de la sesión y conserva el vínculo entre las preguntas y las condiciones que las originaron.

#diagrama("cuestionario", [Proceso de generación y consolidación del cuestionario.])

El punto de partida son los grupos de evidencia del campo de elegibilidad configurado. Cada condición se identifica mediante una huella SHA-256 calculada a partir del identificador del registro y del grupo de evidencia completo. Esta identidad depende del contenido y no de la posición en una lista, que puede variar al actualizarse la ficha. Las condiciones con texto idéntico se procesan una sola vez en la etapa inicial, pero conservan las referencias a todas las convocatorias de las que proceden.

La generación y consolidación de las preguntas sigue estas etapas:

1. *Descubrir atributos.* Para cada texto distinto, el generador propone hasta cinco hechos sobre el solicitante o su actividad que puedan cambiar la evaluación de la condición. Por ejemplo, una regla territorial puede dar lugar al atributo «ubicación de la entidad». Algunas condiciones no producen ningún atributo.
2. *Formular y validar preguntas.* El generador examina cada propuesta junto con su condición de origen y formula una pregunta neutral e independiente. Asigna puntuaciones de calidad y generalidad de cero a tres. Se descartan las propuestas con calidad inferior a dos y las preguntas o etiquetas vacías. La respuesta debe tener la estructura y los identificadores esperados.
3. *Reunir preguntas idénticas.* Las preguntas con la misma redacción, normalizada por mayúsculas, espacios y signo de interrogación final, se reúnen conservando sus vínculos con las condiciones originales.
4. *Comparar y consolidar.* Se buscan preguntas relacionadas mediante sus etiquetas y vectores. El generador determina si sus respuestas son equivalentes, si una permite responder a la otra o si deben mantenerse separadas. Las preguntas consolidadas reúnen las referencias a sus condiciones.
5. *Seleccionar preguntas generales.* Se eligen hasta cinco para el inicio de la sesión. Deben alcanzar la puntuación máxima de generalidad y estar vinculadas al menos a dos conjuntos distintos de condiciones. Se favorecen la calidad y la cobertura, y se penaliza el solapamiento con las preguntas ya elegidas. Las demás se conservan para el seguimiento.

La comparación del cuarto paso no se realiza entre todos los pares posibles. Para cada pregunta se seleccionan hasta tres vecinas, dando prioridad a las que comparten etiqueta y después a la similitud vectorial. También se comparan entre sí las candidatas preseleccionadas para el cuestionario inicial. La similitud propone pares para su revisión, pero no determina por sí sola la consolidación.

La consolidación solo absorbe preguntas cubiertas *directamente* por la respuesta conservada. No se deducen relaciones transitivas: que una pregunta cubra a una segunda y esta a una tercera no basta, por sí solo, para fusionar las tres. Esta comprobación intenta evitar que se unan preguntas sobre entidades, funciones o periodos diferentes solo por tratar un tema parecido. La selección de preguntas generales se realiza primero sobre las candidatas y se repite tras la consolidación.

El cuestionario se sustituye en una transacción en el esquema `funding`. Una tabla conserva las condiciones, otra las preguntas y una tercera la relación de muchos a muchos entre ambas. La cobertura de una pregunta se calcula como el número de convocatorias distintas a las que está vinculada y se utiliza al ordenar preguntas de seguimiento. Conservar estas relaciones permite volver de una pregunta a las condiciones que puede ayudar a evaluar.

== Recuperación y evaluación del perfil

La recomendación combina dos señales complementarias. La *afinidad semántica* mide la relación entre la descripción de la entidad y el resumen de cada convocatoria. La *evaluación de elegibilidad* contrasta las características aportadas por el solicitante con las condiciones extraídas de la fuente. La primera ayuda a encontrar oportunidades relacionadas con el proyecto; la segunda permite considerar requisitos que pueden no quedar reflejados en la similitud del resumen.

La interfaz solicita una descripción de la entidad, sus proyectos e intereses, junto con las respuestas a un máximo de cinco preguntas generales. La descripción es obligatoria y las respuestas vacías se omiten. El proceso sigue tres pasos:

1. *Recuperación semántica.* Se codifica únicamente la descripción y se comparan su vector y los vectores de los resúmenes mediante distancia coseno. Se recuperan hasta cien candidatos. Las respuestas al cuestionario no modifican esta primera selección.
2. *Evaluación de condiciones.* Para cada candidato, el modelo de decisión contrasta cada evidencia de elegibilidad con el perfil completo: la descripción y las respuestas disponibles. Las demás condiciones de la convocatoria se incluyen como contexto para considerar alternativas y excepciones.
3. *Ordenación.* Se combinan la afinidad semántica y la puntuación de elegibilidad de cada candidato. Las convocatorias con un incumplimiento concluyente se ocultan en la interfaz; las que tienen condiciones pendientes quedan como preliminarmente elegibles. La ausencia de evidencias de elegibilidad conserva el estado incierto. La agregación y la fórmula se detallan en la sección siguiente.

#diagrama("recomendacion", [Recuperación semántica y evaluación de elegibilidad para la ordenación de convocatorias.]) <recomendacion>

El enfoque es híbrido porque utiliza tanto el contenido semántico como la evaluación de requisitos a partir de las características aportadas. La recuperación limita el conjunto que se evalúa: una convocatoria fuera de los cien candidatos no puede incorporarse al resultado por cumplir las condiciones. La elegibilidad sigue siendo una valoración provisional, condicionada por las evidencias extraídas y los datos disponibles del solicitante.

Por cada candidato se construye una tarea de decisión para cada condición. El grupo de menciones cubiertas acompaña a la evidencia representativa y las evaluaciones se distribuyen entre un máximo de ocho hilos de trabajo.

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

La agregación sigue un orden de prioridad. Un incumplimiento concluyente basta para marcar el registro como incompatible, con componente de elegibilidad $E=0$. Si no se extrajo ninguna condición, el registro queda incierto y también recibe $E=0$. Si existe alguna condición indeterminada, el resultado es *preliminarmente elegible* y $E=min(m,0.5)$. Este estado indica que no se ha detectado una incompatibilidad concluyente, pero quedan requisitos por comprobar. Si todas las condiciones son inaplicables, el resultado sigue siendo incierto, con el mismo límite de puntuación. En los demás casos el resultado es aparentemente elegible y $E=m$.

Sea $d$ la distancia coseno entre el resumen y la descripción del solicitante, y $w$ el peso de elegibilidad. La puntuación de ordenación es

$ A = max(0, min(1,1-d/2)), quad S = (1-w) A + w E. $

En la configuración estudiada $w=0.25$. Los empates se resuelven por identificador ascendente. La interfaz oculta las incompatibilidades después de la evaluación, conservando internamente los candidatos originales para futuras revisiones.

#figure(table(
  columns: (1.3fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Candidato], [Distancia], [Afinidad], [Mínimo], [Elegibilidad], [Total]),
  [A - Preliminarmente elegible], [0,20], [0,90], [0,70], [0,50], [0,800],
  [B - Admisible según el perfil], [0,40], [0,80], [0,92], [0,92], [0,830],
), caption: [Ejemplo controlado de cambio de orden por el componente de elegibilidad.])

En A la alternativa más probable obtiene 0,69, a pesar de que la suma favorable llega a 0,70. Por ello se aplica el límite de 0,50. B queda por delante al combinar ambas señales. La diferencia entre sus puntuaciones, expresada en función del peso, es $S_B - S_A = -0.10 + 0.52 w$. El orden se invierte al superar un peso aproximado de 0,192. El ejemplo muestra cuánto depende la interpretación de una posición del valor elegido para ese parámetro.

== Preguntas de seguimiento

Tras la primera búsqueda se identifican las condiciones indeterminadas de los registros preliminarmente elegibles. Cada pregunta pendiente se puntúa por el número de registros distintos de ese conjunto que podría aclarar. En caso de empate se prefiere la de mayor cobertura general y, después, la de menor identificador. Se muestran hasta tres preguntas por ronda y se registran como intentadas también las que el usuario deja en blanco.

Al recibir alguna respuesta nueva, la aplicación vuelve a evaluar el conjunto recuperado al inicio, incluidas las oportunidades que antes quedaron ocultas. Esto permite corregir una interpretación anterior si el solicitante aporta una excepción. Para cambiar el conjunto de candidatos se realiza una nueva búsqueda con la descripción actualizada. Las dos interacciones corresponden a necesidades diferentes del usuario, precisar hechos sobre un proyecto o redefinir el proyecto que quiere financiar.

== Consulta con citas verificables

Una vez seleccionada una oportunidad, se pueden examinar sus condiciones y abrir una consulta documental. El almacén conserva el resumen del registro seleccionado y ordena por similitud los fragmentos HTML y los documentos vinculados exclusivamente a ese registro. Los documentos compartidos por varios registros se excluyen, pues el enlace no permite determinar qué disposiciones concretas se aplican. Se recuperan hasta seis pasajes. Cada uno recibe un identificador de cita que permite reconstruir la fuente sin pedir al generador que escriba una URL.

#diagrama("consulta", [Secuencia de recuperación, generación de afirmaciones, validación de citas y decisión de responder o abstenerse.]) <consulta>

El generador recibe el texto de la pregunta y los pasajes identificados. La estructura de salida contiene una lista de afirmaciones y una indicación de si la respuesta es completa. Cada afirmación debe incluir su texto, el identificador de un pasaje y una cita literal contigua. Si la estructura es inválida o no queda ninguna afirmación respaldada, la interfaz comunica que la evidencia verificada es insuficiente.

El primer control por afirmación comprueba que la cita y la afirmación contienen texto, que el identificador existe y que la cita aparece en el pasaje, admitiendo diferencias de espacio en blanco. Se conserva el fragmento original. El segundo presenta al modelo de decisión la oportunidad, la pregunta, la afirmación, la cita y el contexto. El apoyo debe alcanzar 0,70 y superar la puntuación de falta de respaldo; también se exige que la evidencia sea aplicable a la oportunidad. Se descartan las afirmaciones no respaldadas individualmente y se advierte cuando la respuesta es parcial. La exclusividad del enlace y el control semántico no garantizan por sí solos la aplicabilidad.

Para un PDF, la dirección se reconstruye con un fragmento de página. Para una sección HTML se añade el ancla si existe. En los demás casos se conserva la dirección de origen. El usuario puede desplegar el texto citado y seguir el enlace. El historial se separa por oportunidad; se utilizan hasta tres turnos anteriores para reformular preguntas dependientes del contexto antes de recuperar los pasajes. El historial no se utiliza como evidencia documental.
