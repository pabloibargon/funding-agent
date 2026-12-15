#import "../assets/figuras.typ": diagrama, ejemplo
= Recomendación y consulta <motor>

Funding Agent prepara las preguntas antes de que el solicitante inicie la sesión. Durante la búsqueda utiliza el perfil para ordenar las convocatorias y, cuando el usuario elige una, recupera los pasajes necesarios para responder a sus consultas.

== Generación del cuestionario <cuestionario>

Funding Agent parte de las condiciones de elegibilidad de todos los registros del catálogo. Como en el #link(<extraccion-atributos>)[descubrimiento de atributos del apartado 5.1], genera propuestas individuales, las compara y elimina redundancias. Aquí el objetivo es aprovechar una misma respuesta para evaluar varias condiciones.

*1. Descubrir atributos.* El generador procesa una vez cada texto distinto y propone hasta cinco atributos por condición. En esta ejecución propuso uno por texto, ya expresado como pregunta.

#ejemplo([UKRI - condiciones de elegibilidad y atributos propuestos], [
#table(columns: (52pt, 1fr, 1fr), inset: 5pt, stroke: none, fill: (_, y) => if y == 0 { rgb("#15516a") },
  table.header([Registro], [Texto extraído], [Atributo propuesto]),
  [680, 683], [This competition is open to collaborations only.],
  [*A1* - Is the applicant a single entity or a collaboration of multiple entities?],
  [700], [This competition is open to single applicants and collaborations.],
  [*A2* - Is the applicant a single individual or part of a collaboration?],
  [709], [To lead a collaborative project your organisation must be a UK registered business.],
  [*A3* - Is the applicant a UK registered business?],
)
])

*2. Formular y validar preguntas.* El generador puntúa la calidad y la generalidad de cada pregunta de cero a tres. Las tres propuestas superaron el mínimo de dos puntos de calidad y conservaron su redacción original.

#ejemplo([Validación - extracto del registro de ejecución], [
```text
Accepted A1 (quality=3, broadness=2): Is the applicant a single entity or a
collaboration of multiple entities?
Accepted A2 (quality=3, broadness=2): Is the applicant a single individual
or part of a collaboration?
Accepted A3 (quality=3, broadness=2): Is the applicant a UK registered business?
Accepted 3 attribute questions; 3 after exact deduplication
```
])

#pagebreak(weak: true)
*3. Comparar y consolidar preguntas.* Tras reunir las preguntas idénticas, Funding Agent selecciona hasta tres candidatas por pregunta según la etiqueta y la similitud vectorial. También compara entre sí las preseleccionadas para abrir el cuestionario. El modelo decide si las respuestas son equivalentes, si una permite contestar a la otra o si deben mantenerse separadas.

#ejemplo([UKRI - comparación y consolidación de preguntas], [
```json
{
  "P1": {"a": "A1", "b": "A2", "relation": "a_answers_b"},
  "P2": {"a": "A1", "b": "A3", "relation": "separate"},
  "P3": {"a": "A2", "b": "A3", "relation": "separate"}
}
```

El modelo determina que responder a A1 permite contestar también a A2 (@traza-consolidacion). Al consolidarlas, una sola pregunta permite evaluar la condición de participación individual o en colaboración en *tres registros* (680, 683 y 700). A3 se mantiene separada porque pregunta si la empresa está registrada en el Reino Unido.

#figure(
  block(width: 100%)[
    #set text(size: 9pt, fill: rgb("#173753"))
    #set par(justify: false, leading: 0.4em)
    #let card(label, body, project: false) = {
      let ink = if project { rgb("#854609") } else { rgb("#006b72") }
      block(width: 100%, height: 100%, radius: 4pt, inset: 6pt,
        fill: if project { rgb("#fff3df") } else { rgb("#e3f5f2") },
        stroke: 0.7pt + ink,
        align(center + horizon)[
          #text(fill: ink, weight: "bold", label)
          #v(4pt)
          #body
        ])
    }
    #let stage(title) = block(width: 100%, fill: rgb("#173753"), radius: 3pt,
      inset: 5pt, text(weight: "bold", fill: white, title))
    #stage[Preguntas aceptadas y registros de origen]
    #grid(columns: (1fr, 1fr, 1fr), column-gutter: 5pt, rows: (76pt, 23pt, 58pt),
      card([A1 - 680, 683], [Is the applicant a single entity or a collaboration of multiple entities?]),
      card([A2 - 700], [Is the applicant a single individual or part of a collaboration?]),
      card([A3 - 709], [Is the applicant a UK registered business?], project: true),
      grid.cell(colspan: 2, align: center + horizon, text(fill: rgb("#006b72"), weight: "bold")[↓ A1 cubre A2 ↓]),
      align(center + horizon, text(fill: rgb("#854609"), weight: "bold")[↓ Independiente]),
      grid.cell(colspan: 2, card([A1 - 680, 683, 700], [Is the applicant a single entity or a collaboration of multiple entities?])),
      card([A3 - 709], [Is the applicant a UK registered business?], project: true),
    )
  ],
  kind: image,
  caption: [Consolidación de las preguntas generadas a partir de cuatro condiciones de UKRI.],
) <traza-consolidacion>
])

*4. Seleccionar las preguntas iniciales.* Funding Agent combina la generalidad que asigna el modelo con la cobertura de cada pregunta. Para optar al cuestionario inicial, una pregunta debe obtener tres puntos de generalidad y abarcar al menos dos conjuntos distintos de condiciones.

La pregunta A1 cubre tres registros, pero dos comparten el mismo requisito. Al ordenar las candidatas, Funding Agent cuenta los conjuntos distintos de condiciones que cubre cada una. Así evita que la repetición de un requisito idéntico aumente su prioridad. También tiene en cuenta la calidad y penaliza el solapamiento con las preguntas ya elegidas.

El sistema repite la selección tras consolidar las propuestas y conserva hasta cinco preguntas para el inicio de la sesión. Las demás quedan disponibles para el seguimiento.

== Recuperación y evaluación del perfil <perfil>

La recomendación es híbrida (@recomendacion). La *afinidad semántica* indica cuánto se parece el proyecto al tema de una ayuda. La *elegibilidad* depende de hechos concretos, como la ubicación o el tamaño de la entidad. Dos empresas con proyectos idénticos pueden recibir valoraciones distintas por sus características.

El solicitante describe su proyecto y puede responder hasta cinco preguntas generales. La aplicación omite las respuestas vacías y sigue tres pasos.

1. *Recuperación semántica.* Se codifica únicamente la descripción y se comparan su vector y los vectores de los resúmenes mediante distancia coseno. Se recuperan hasta cien candidatos. Las respuestas al cuestionario no modifican esta primera selección.
2. *Evaluación de condiciones.* Para cada candidato, el modelo de decisión contrasta cada evidencia de elegibilidad con el perfil completo: la descripción y las respuestas disponibles. Las demás condiciones de la convocatoria se incluyen como contexto para considerar alternativas y excepciones.
3. *Ordenación.* Se combinan ambas señales según la #link(<orden>)[regla de puntuación]. La interfaz oculta las convocatorias con un incumplimiento confirmado.

#diagrama("recomendacion", [Recuperación semántica y evaluación de elegibilidad para la ordenación de convocatorias.]) <recomendacion>

La primera selección delimita el alcance de la segunda. Una ayuda que queda fuera de las cien candidatas no llega a evaluarse, aunque la entidad cumpla todos sus requisitos.

#pagebreak(weak: true)
Por cada candidato se construye una tarea de decisión para cada condición. El grupo de menciones cubiertas acompaña a la evidencia representativa y las evaluaciones se distribuyen entre un máximo de ocho hilos de trabajo.

#figure(table(
  columns: (1fr, 2.25fr),
  table.header([Estado], [Interpretación para una condición]),
  [Cumplida], [Los hechos aportados satisfacen la regla aplicable.],
  [Incumplida], [Existe una incompatibilidad concluyente con un requisito obligatorio, consideradas las alternativas disponibles.],
  [No aplicable], [La regla corresponde a otro supuesto o el enunciado carece de requisitos para el solicitante.],
  [Indeterminada], [Faltan datos de la entidad o contexto para decidir.],
), caption: [Estados que utiliza Funding Agent al contrastar cada condición.])

El sistema adopta la opción más probable si alcanza 0,70. En caso contrario, el requisito queda indeterminado.

== Agregación y ordenación <orden>

*Elegibilidad.* Para cada condición $i$ se suman las puntuaciones de cumplimiento y de inaplicabilidad. La menor de esas sumas expresa el apoyo que recibe la condición más débil del conjunto $I$.

$ m = min_(i in I) (p_i ("cumplida") + p_i ("no aplicable")). $

La primera regla que se cumple determina el estado y la puntuación de elegibilidad $E$.

+ *Incompatible.* Hay un incumplimiento confirmado. $E=0$.
+ *Incierto.* No se extrajo ninguna condición. $E=0$.
+ *Preliminarmente elegible.* Queda algún requisito por comprobar. $E=min(m,0.5)$.
+ *Incierto.* Todas las condiciones son inaplicables. $E=min(m,0.5)$.
+ *Aparentemente elegible.* Se cumplen todos los requisitos aplicables. $E=m$.

*Afinidad semántica.* La afinidad $A$ mide la proximidad temática entre la descripción del proyecto y el resumen de la convocatoria. Se calcula a partir de la distancia coseno $d$ entre sus vectores.

$ A = 1 - d/2 $

La similitud del coseno varía entre $-1$ y $1$. Como la distancia se obtiene restando esa similitud a la unidad, $d$ varía entre $0$ y $2$. Dividir por dos lleva la distancia a la misma escala de cero a uno que la elegibilidad. Restar el resultado a uno invierte el sentido de la escala para que una mayor proximidad reciba una puntuación más alta. Así, una distancia de 0,20 equivale a una afinidad de 0,90.

#pagebreak(weak: true)
*Puntuación final.* El peso $w$ determina cuánto influye la elegibilidad en el orden de las convocatorias.

$ S = (1-w) A + w E $

Con $w=0.25$, la afinidad pesa un 75 % y la elegibilidad un 25 %. Los empates se resuelven por identificador ascendente.

#figure(table(
  columns: (1.3fr, auto, auto, auto, auto, auto),
  align: (left, right, right, right, right, right),
  table.header([Candidato], [Distancia], [Afinidad], [Mínimo], [Elegibilidad], [Total]),
  [A - Preliminarmente elegible], [0,20], [0,90], [0,70], [0,50], [0,800],
  [B - Admisible según el perfil], [0,40], [0,80], [0,92], [0,92], [0,830],
), caption: [Ejemplo controlado de cambio de orden por el componente de elegibilidad.])

== Preguntas de seguimiento <seguimiento>

Las preguntas generales del #link(<cuestionario>)[cuestionario inicial] permiten elaborar un primer perfil del solicitante. Una vez presentada la lista de convocatorias, el usuario puede afinar las recomendaciones respondiendo a preguntas de seguimiento. Su selección depende de los requisitos que quedan por aclarar en esa búsqueda.

+ *Identificar los requisitos pendientes.* Funding Agent revisa las convocatorias clasificadas como inciertas o preliminarmente elegibles. Para cada condición indeterminada, recupera las preguntas específicas que podrían resolverla.
+ *Priorizar las preguntas.* La aplicación muestra hasta tres por ronda. Da prioridad a las que pueden aclarar requisitos de más convocatorias de la lista. En caso de empate, favorece la pregunta con mayor cobertura en el catálogo y, por último, la de menor identificador.
+ *Actualizar las recomendaciones.* Si el usuario aporta algún dato nuevo, Funding Agent lo incorpora al perfil y vuelve a evaluar todas las candidatas iniciales, incluidas las ocultas. La afinidad semántica se mantiene porque la descripción del proyecto sigue siendo la misma. La nueva información puede cambiar la elegibilidad y, con ella, el orden y la visibilidad de las convocatorias.

Al enviar la ronda, las preguntas que el usuario deja en blanco se retiran también de las siguientes. El usuario puede seguir afinando el perfil mientras queden preguntas útiles o consultar directamente las convocatorias que le interesen.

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
