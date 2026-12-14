#import "../assets/figuras.typ": diagrama
= Recomendación y consulta <motor>

Funding Agent prepara las preguntas antes de que el solicitante inicie la sesión. Durante la búsqueda utiliza el perfil para ordenar las convocatorias y, cuando el usuario elige una, recupera los pasajes necesarios para responder a sus consultas.

== Generación del cuestionario <cuestionario>

¿Dónde está establecida la entidad? Una sola respuesta permite comprobar requisitos territoriales de varias convocatorias. El generador busca este tipo de preguntas y conserva el vínculo con las condiciones que motivaron cada una.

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

== Recuperación y evaluación del perfil <perfil>

La recomendación es híbrida (@recomendacion). La *afinidad semántica* indica cuánto se parece el proyecto al tema de una ayuda. La *elegibilidad* depende de hechos concretos, como la ubicación o el tamaño de la entidad. Dos empresas con proyectos idénticos pueden recibir valoraciones distintas por sus características.

El solicitante describe su proyecto y puede responder hasta cinco preguntas generales. La aplicación omite las respuestas vacías y sigue tres pasos.

1. *Recuperación semántica.* Se codifica únicamente la descripción y se comparan su vector y los vectores de los resúmenes mediante distancia coseno. Se recuperan hasta cien candidatos. Las respuestas al cuestionario no modifican esta primera selección.
2. *Evaluación de condiciones.* Para cada candidato, el modelo de decisión contrasta cada evidencia de elegibilidad con el perfil completo: la descripción y las respuestas disponibles. Las demás condiciones de la convocatoria se incluyen como contexto para considerar alternativas y excepciones.
3. *Ordenación.* Se combinan ambas señales según la #link(<orden>)[regla de puntuación]. La interfaz oculta las convocatorias con un incumplimiento confirmado.

#diagrama("recomendacion", [Recuperación semántica y evaluación de elegibilidad para la ordenación de convocatorias.]) <recomendacion>

La primera selección delimita el alcance de la segunda. Una ayuda que queda fuera de las cien candidatas no llega a evaluarse, aunque la entidad cumpla todos sus requisitos.

Por cada candidato se construye una tarea de decisión para cada condición. El grupo de menciones cubiertas acompaña a la evidencia representativa y las evaluaciones se distribuyen entre un máximo de ocho hilos de trabajo.

#figure(table(
  columns: (1fr, 2.25fr),
  table.header([Estado], [Interpretación para una condición]),
  [Cumplida], [Los hechos aportados satisfacen la regla aplicable.],
  [Incumplida], [Existe una incompatibilidad concluyente con un requisito obligatorio, consideradas las alternativas disponibles.],
  [No aplicable], [La regla corresponde a otro supuesto o el enunciado carece de requisitos para el solicitante.],
  [Indeterminada], [Faltan datos de la entidad o contexto para decidir.],
), caption: [Estados que utiliza Funding Agent al contrastar cada condición.])

El sistema adopta la opción más probable si alcanza 0,70. En caso contrario, el requisito queda indeterminado. Por ejemplo, si la cooperativa aún no sabe quién coordinará el consorcio, la cuestión sigue abierta.

== Agregación y ordenación <orden>

Para cada condición $i$ se suman las puntuaciones de cumplimiento y de inaplicabilidad. La menor de esas sumas expresa el apoyo que recibe la condición más débil del conjunto $I$.

$ m = min_(i in I) (p_i ("cumplida") + p_i ("no aplicable")). $

La primera regla que se cumple determina el estado y la puntuación de elegibilidad $E$.

+ *Incompatible.* Hay un incumplimiento confirmado. $E=0$.
+ *Incierto.* No se extrajo ninguna condición. $E=0$.
+ *Preliminarmente elegible.* Queda algún requisito por comprobar. $E=min(m,0.5)$.
+ *Incierto.* Todas las condiciones son inaplicables. $E=min(m,0.5)$.
+ *Aparentemente elegible.* Se cumplen todos los requisitos aplicables. $E=m$.

Sea $d$ la distancia coseno entre el resumen y la descripción del solicitante, y $w$ el peso de elegibilidad. La puntuación de ordenación es

$ A = max(0, min(1,1-d/2)), quad S = (1-w) A + w E. $

Con $w=0.25$, la afinidad pesa un 75 % y la elegibilidad un 25 %. Los empates se resuelven por identificador ascendente.

#figure(table(
  columns: (1.3fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Candidato], [Distancia], [Afinidad], [Mínimo], [Elegibilidad], [Total]),
  [A - Preliminarmente elegible], [0,20], [0,90], [0,70], [0,50], [0,800],
  [B - Admisible según el perfil], [0,40], [0,80], [0,92], [0,92], [0,830],
), caption: [Ejemplo controlado de cambio de orden por el componente de elegibilidad.])

En A, la opción más probable obtiene 0,69. Aunque la suma favorable llega a 0,70, la puntuación se limita a 0,50. B queda por delante. Como $S_B - S_A = -0.10 + 0.52 w$, el orden cambia cuando el peso supera aproximadamente 0,192.

== Preguntas de seguimiento <seguimiento>

La aplicación prioriza las preguntas que aclaran requisitos pendientes de más candidatas preliminarmente elegibles. Los empates se resuelven por cobertura general y luego por identificador ascendente. Se muestran hasta tres preguntas por ronda. Las preguntas se retiran tras mostrarlas, incluso si se dejan en blanco.

Cada respuesta permite revisar todas las candidatas iniciales, incluidas las ocultas. Cambiar la descripción inicia una búsqueda nueva.

#pagebreak(weak: true)
== Consulta con citas verificables <verificacion>

Para responder sobre una convocatoria, el sistema conserva su resumen y recupera hasta seis pasajes por similitud. Busca en la ficha y en los anexos exclusivos de esa ayuda. Excluye los documentos compartidos porque el enlace no precisa qué disposiciones se aplican. Cada pasaje recibe un identificador de cita.

#diagrama("consulta", [Secuencia de recuperación, generación de afirmaciones, validación de citas y decisión de responder o abstenerse.]) <consulta>

El generador indica si la respuesta está completa y asocia cada afirmación con un pasaje y una cita literal. Si el formato falla o ninguna afirmación supera los controles, el sistema se abstiene.

Cada afirmación pasa dos controles (@consulta).

+ *Cita literal.* Se comprueba que la afirmación y la cita tengan contenido, que exista el identificador y que el pasaje contenga la cita. Solo se admiten diferencias de espacios en blanco.
+ *Respaldo.* El modelo contrasta la afirmación con la pregunta, la cita y su contexto. El texto debe aplicarse a la convocatoria y la puntuación de respaldo debe alcanzar 0,70 y superar la de falta de respaldo.

La interfaz muestra las afirmaciones que superan ambos controles y avisa si la respuesta es parcial.

El lector puede abrir la página del PDF o la sección HTML citada. Si falta el ancla, el enlace lleva a la dirección de origen. El sistema utiliza hasta tres turnos anteriores de la misma convocatoria para aclarar la pregunta. Solo los documentos sirven de evidencia.
