#import "../assets/figuras.typ": diagrama, ejemplo
= Rastreo e ingesta documental <rastreo>

Crawlstr es un *motor genérico de rastreo y extracción* diseñado para apoyarse en modelos de pocos miles de millones de parámetros. La definición de los registros y las propiedades buscadas se separa de la navegación y el procesamiento documental, de modo que el mismo motor puede aplicarse a distintos dominios.

El programa reduce cada decisión a un conjunto de opciones. Playwright ejecuta la acción elegida y el código comprueba su efecto antes de continuar.

A lo largo del capítulo se utiliza como ejemplo el buscador de UK Research and Innovation (UKRI) y la oportunidad #link("https://www.ukri.org/opportunity/full-adopt-grant-round-11/")[Full ADOPT Grant: Round 11]. El #link(<ukri>)[anexo B] recoge las capturas del portal y los intercambios con el modelo.

#set par(leading: 0.56em, spacing: 0.80em)
== Definición del objetivo

Para indicar a Crawlstr dónde empezar y qué buscar, se le pasa como argumento un archivo de configuración con la dirección web, el objetivo y las exclusiones. Como estos criterios dependen de cada uso, el paquete carece de una configuración predeterminada. A continuación se reproduce la definición empleada para buscar financiación.

#ejemplo([Ejemplo - objetivo para oportunidades de financiación], [
```yaml
description: funding opportunities
record_definition: >
  An individual opportunity to apply for funding, such as a grant,
  fellowship or call for proposals. The record must describe an
  opportunity to apply, not a project that has already received funding.
record_exclusions:
  - Already funded projects, ongoing or completed
  - Grant awards and funding results
  - Directories and collections of opportunities
  - Funding organisations
  - News articles and funding announcements
  - Application guidance
```
])

El objetivo es una oportunidad individual para solicitar financiación; la lista excluye, entre otros, proyectos ya financiados, resoluciones, directorios y guías. Esta distinción es importante cuando un portal devuelve conjuntamente convocatorias, fichas de proyectos ejecutados y páginas informativas.

Una vez que Crawlstr acepta un listado a partir de esa definición, trata cada fila como un registro. En una página que mezcla convocatorias y noticias, por ejemplo, puede haber acertado al elegir el listado y aun así incorporar noticias al catálogo. El banco de evaluación aísla la clasificación de cada fila para identificar los casos ambiguos.

#pagebreak(weak: true)
#set par(leading: 0.63em, spacing: 0.94em)
== Qué es ARIA y qué observa el navegador

#link("https://www.w3.org/TR/wai-aria-1.2/")[WAI-ARIA] es una especificación del W3C para comunicar la función, las propiedades y el estado de elementos de una interfaz a las tecnologías de asistencia. Por ejemplo, permite expresar que un componente actúa como botón, que una sección es navegación o que un control está expandido. Los elementos HTML nativos también aportan semántica accesible sin necesitar atributos ARIA explícitos.

El navegador combina esa información en un *árbol de accesibilidad*. Crawlstr obtiene una instantánea mediante Playwright y la transforma en una representación textual con roles, nombres, valores y relaciones. Un encabezado y el enlace que contiene pueden aparecer como nodos relacionados, mientras que los detalles visuales de estilo quedan fuera de esa descripción. La representación no es necesariamente una copia completa del DOM: depende de la accesibilidad de la página y de cómo el navegador exponga sus elementos. El recuadro muestra un fragmento de la instantánea que se entrega al agente, antes de reducir la vista y añadir referencias de acción.

#ejemplo([Ejemplo - fragmento de una instantánea ARIA de UKRI], [
#text(fill: rgb("#15516a"))[Fragmento de la instantánea ARIA observada por Playwright; se conserva la estructura de roles y nombres.]

```yaml
- 'heading "Full ADOPT Grant: Round 11" [level=3]':
  - 'link "Full ADOPT Grant: Round 11"':
    - /url: https://www.ukri.org/opportunity/full-adopt-grant-round-11/
```
])

La referencia vincula la descripción que recibe el modelo con el elemento que Playwright debe manipular, de modo que basta con elegir una de las acciones propuestas por el programa. Si falla, el agente solo podrá volver a elegirla cuando cambie la dirección o la vista.

Este enfoque ayuda a encontrar patrones como filas, tarjetas o enlaces sin depender de una clase CSS concreta. También tiene límites: una interfaz mal etiquetada, contenido omitido o varias acciones con el mismo nombre pueden dificultar la observación o la resolución de una referencia. La comprobación posterior en el navegador sigue siendo necesaria.

#pagebreak(weak: true)
#set par(leading: 0.54em, spacing: 0.78em)
== Estructura general de un agente

Los agentes de navegación comparten una misma estructura. Cada uno dispone de un *objetivo*, unas instrucciones, un conjunto de acciones permitidas y un procedimiento que comprueba si ha terminado su tarea. Todos trabajan sobre una sesión de Chromium controlada mediante la interfaz síncrona de Playwright y utilizan el cliente de decisión cuando necesitan elegir entre alternativas.

El ciclo de la @bucle-agente se repite hasta alcanzar el objetivo o agotar las acciones y los pasos disponibles.

1. *Comprobar el objetivo.* El agente examina si ya ha terminado; por ejemplo, puede encontrar el listado nada más abrir la página.
2. *Observar y preparar acciones.* Si falta trabajo, representa una vista acotada de la página y construye las acciones que están disponibles en ella.
3. *Elegir y actuar.* Playwright ejecuta la acción que el modelo elige entre las opciones disponibles o, cuando solo queda una, la que el programa puede seleccionar directamente.
4. *Registrar y repetir.* En cada paso se guardan la acción intentada, la dirección, la vista y los errores que se hayan producido. El ciclo termina al alcanzar el objetivo, quedarse sin acciones o agotar el presupuesto de pasos.

#diagrama("bucle_agente", [Bucle común de comprobación, observación, selección de acciones y ejecución del agente.]) <bucle-agente>

Las acciones posibles dependen del agente. Entre las que comparten se encuentran:

- *Inspeccionar* una zona para centrar la observación en una parte del árbol, o restablecer la vista general.
- *Pulsar* un control identificado en la instantánea, por ejemplo, un botón o un enlace.
- *Buscar* mediante una de las consultas definidas en la configuración.

#pagebreak(weak: true)
#set par(leading: 0.56em, spacing: 0.78em)
=== Implementación de los agentes

La coordinación se ha implementado directamente en el proyecto, sin recurrir a un framework de agentes como LangChain. La secuencia de tareas es conocida y cada agente comparte el mismo bucle, por lo que una clase común y especializaciones para cada objetivo permiten expresar las transiciones necesarias. Esta elección proporciona un *control granular* sobre qué parte del estado se presenta, qué acciones están disponibles en cada paso, cuándo se consulta al modelo y cómo se comprueba su respuesta antes de actuar.

Esta separación facilita el uso de un *modelo de decisión* pequeño, ya que el cliente puede limitar las alternativas a las acciones disponibles en cada paso. Según la tarea, el servicio devuelve una elección o una distribución de probabilidades que el programa interpreta aplicando sus propios umbrales y comprobaciones antes de actuar.

Esta elección obliga a mantener en Crawlstr la lógica de ejecución, el historial y el tratamiento de errores.

== Agente de consentimiento

A partir de la dirección y de una vista accesible de la página, el primer agente debe determinar si un aviso de cookies impide acceder al contenido. La dificultad está en distinguir un diálogo que aún requiere una respuesta de un enlace permanente que permite reabrir las preferencias.

Cuando necesita intervenir, el agente comprueba el estado de la página después de cada acción, ya sea inspeccionar una zona, restablecer la vista o pulsar un control. La búsqueda de registros comienza en cuanto el contenido queda accesible, salvo que antes se agote el presupuesto de acciones y se interrumpa la navegación.

== Agente de descubrimiento de registros

Si la página ya contiene un listado como el de la @ejemplo-listado que cumple el objetivo, el agente da por terminada la búsqueda. En caso contrario, puede inspeccionar la página, pulsar controles o lanzar una de las búsquedas permitidas.

Esta es la parte más determinista del proceso: el programa utiliza la estructura del documento para detectar grupos candidatos, aunque después recurre al modelo para elegir y validar el que corresponde al objetivo. Busca elementos hermanos que compartan rol y secuencia de roles hijos. Así puede proponer como colección tanto filas de una tabla como tarjetas representadas por artículos. También reconoce secuencias contiguas de encabezado, descripción y enlace cuando el árbol de accesibilidad presenta los campos de varias tarjetas al mismo nivel. Se excluyen zonas de navegación y se conservan hasta 12 grupos candidatos.

El modelo compara los grupos a partir de ejemplos del principio, el centro y el final. Para validar el grupo elegido, vota sobre una muestra aleatoria de hasta 20 elementos sin reemplazo, aunque a partir del quinto voto la consulta termina si una opción supera el doble de votos de la otra. Una mayoría favorable basta para aceptar el grupo, con el riesgo de incluir filas ajenas si la colección es heterogénea. Si el grupo se rechaza, el agente puede valorar el siguiente.

#diagrama("navegacion", [Secuencia de observación, validación de la colección, compilación del localizador y comprobación del avance.]) <navegacion>

El compilador de la @navegacion busca un localizador de Playwright que recupere de una vez todos los registros del grupo y comprueba tanto su identidad como su orden. Si una tarjeta promocional sustituyera a una convocatoria, un simple recuento de filas pasaría por alto el error.

Si la validación falla, se conservan los elementos de la primera página. Si tiene éxito, el navegador reutiliza el patrón en las páginas siguientes, aunque cambie el número de registros.

== Agente de paginación

El agente busca un control que incorpore registros nuevos y permita repetir el avance. En la @ejemplo-paginacion, pulsar «2» cambia el listado una vez, pero desde la segunda página ese mismo enlace ya no sirve para avanzar. El modelo contrasta la acción, las direcciones y los primeros y últimos registros de cada página para distinguir un destino fijo de un control como «Next».

La búsqueda termina cuando el agente acepta un control reutilizable, aunque puede concluir sin paginación si ninguno resulta adecuado. Si el avance cambia la dirección, se ensaya además un segundo avance y se comprueba que sea posible recuperar el estado anterior. Al reproducir el recorrido hasta el máximo de páginas configurado, el navegador exige en cada paso que el control sea único, esté habilitado y aporte algún registro nuevo.

== Reutilización del recorrido <reutilizar>

Las convocatorias se renuevan con más frecuencia que la estructura del portal. Crawlstr aprovecha esa diferencia para convertir la primera exploración en un procedimiento que el navegador ejecuta sin consultar al modelo de decisión en cada actualización.

Para volver a recorrer un portal, el agente guarda junto a la dirección inicial y la definición del objetivo las acciones que conducen al listado, el localizador de los registros y el control de avance. En UKRI, por ejemplo, el recorrido pasa por «Funding finder» y continúa de una página a otra con «Next page».

En cada ejecución se comprueba que los registros sean visibles, que el control siga disponible y que aparezcan registros nuevos al avanzar. Si cambia el portal, estas señales permitirían al agente detectar el fallo y reconstruir el recorrido.

== Detalle del registro

El resumen que representa cada oportunidad durante la búsqueda se construye a partir de las etiquetas y los valores publicados en la tarjeta. Para conservar el orden de lectura, Crawlstr normaliza los espacios y mantiene solo la primera aparición de cada texto repetido.

Al seguir el primer enlace de la fila, cuya dirección se resuelve respecto a la del navegador, Crawlstr analiza la ficha con Beautiful Soup. Los encabezados delimitan secciones de las que se conservan el nivel, el orden y el ancla cuando están disponibles, mientras que en las tablas se separan las celdas y se introduce un salto entre filas. Cada enlace a un documento queda asociado a la sección donde aparece, lo que permite acotar después la búsqueda de una propiedad a los anexos pertinentes.

En la @ejemplo-detalle, UKRI exige que la empresa que dirige el proyecto esté en Inglaterra y colabore con otra empresa agraria del Reino Unido. La #link(<intervalos>)[extracción de evidencias] conserva el texto que precisa ambos requisitos.

Mientras que pypdf extrae el texto de cada página y conserva la numeración desde uno, python-docx recorre párrafos y tablas en el orden del documento. Si la lectura de un anexo falla, Crawlstr registra el error y continúa con los demás. Cuando varias fichas enlazan el mismo archivo, la huella SHA-256 de sus bytes permite reconocerlo y reutilizar el texto y los vectores.

== Base de datos <datos>

PostgreSQL almacena las convocatorias y pgvector permite buscarlas por similitud. Las relaciones de la @base-datos permiten seguir cada fragmento hasta la sección o el documento del que procede.

#figure(
  image("../assets/base-datos.svg", width: 100%),
  caption: [Esquema de las principales tablas de Crawlstr y sus relaciones.],
) <base-datos>

La tabla `records` representa cada oportunidad mediante su origen, dirección de detalle, resumen y vector. Los campos descubiertos y las evidencias extraídas se guardan en sus metadatos JSON. Una ficha con dirección propia se identifica por el origen y esa dirección; si no dispone de ella, se utiliza la huella del resumen junto con el origen.

Cada registro puede tener varias entradas en `detail_sections`, que conservan el orden y la jerarquía de los apartados de su ficha. Los anexos se almacenan en `documents` y se identifican por la huella de su contenido, de modo que un mismo documento puede asociarse a varias secciones sin duplicarlo. La tabla `section_document` mantiene esas asociaciones.

El texto de las secciones y los documentos se divide en fragmentos almacenados en `content_chunk`, cada uno con su vector. Las tablas `section_chunk` y `document_chunk` relacionan los fragmentos con su fuente y conservan su orden; para los documentos también permiten registrar las páginas. Estas relaciones hacen posible recuperar pasajes por similitud y mostrar su procedencia en la aplicación.

Cuando cambia un resumen se invalidan sus metadatos anteriores y, si se recupera de nuevo la ficha, se actualizan sus secciones. Antes de guardar el enriquecimiento, el sistema comprueba que la información de origen no haya cambiado durante el procesamiento. La aplicación mantiene además tablas propias para relacionar condiciones con las preguntas del cuestionario, descritas en el capítulo de recomendación.

== Medidas de acceso al portal <acceso>

Crawlstr aplica cuatro medidas para limitar las peticiones a cada portal.

- *Política de acceso.* Consulta `robots.txt` para cada origen y conserva la respuesta durante la sesión. Usa el identificador `crawlstr`; si el archivo responde 404 o 410 trata la política como vacía. Otros errores de consulta producen una denegación. También comprueba los destinos de las redirecciones de documentos.
- *Ritmo de interacción.* `browser.action_interval_seconds` fija la pausa mínima entre acciones que cambian la página dentro de una sesión.
- *Ámbito y presupuesto.* Durante la navegación del listado se restringe el cambio del documento principal al origen inicial. Los pasos de los agentes y el número de páginas tienen límites configurables; los anexos enlazados se consultan por separado y sujetos a su propia política de acceso.
- *Estabilización y reutilización.* Tras una interacción se espera a que el contenido deje de cambiar, con un tiempo máximo configurado. Los recorridos compilados y las huellas de documentos permiten reutilizar trabajo, aunque una página modificada puede invalidar un recorrido.
