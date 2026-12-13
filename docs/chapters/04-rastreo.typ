#import "../assets/figuras.typ": diagrama
= Rastreo e ingesta documental

== Definición operativa de una convocatoria

El punto de partida de Crawlstr es una dirección web y una descripción de lo que se desea encontrar. La configuración de financiación incluye oportunidades individuales de solicitar una ayuda, una beca o una subvención. Excluye proyectos ya financiados, resoluciones, directorios, organismos, noticias y guías de solicitud. Esta distinción es importante en portales donde un buscador devuelve conjuntamente convocatorias, fichas de proyectos ejecutados y páginas informativas.

La definición interviene en la selección del listado. Una colección aceptada se recorre como un conjunto de registros. Por tanto, en una página que mezcla tipos de contenido conviene distinguir la idoneidad general del listado de la clasificación de cada una de sus filas. El banco de evaluación aísla esta última decisión para estudiar qué ejemplos resultan ambiguos.

== Observación y acciones del navegador

El navegador Chromium se controla mediante la interfaz síncrona de Playwright. Una instantánea del árbol de accesibilidad representa el contenido mediante roles, nombres, valores y relaciones entre elementos. Estos atributos permiten describir una fila, un enlace o un cuadro de búsqueda con independencia de las clases que el portal utilice para su presentación.

El agente observa una versión acotada del árbol. Cada elemento interactivo visible en esa representación se asocia a una referencia que el navegador puede resolver. Inspeccionar una zona limita la vista a un subconjunto del árbol y restablecerla recupera la vista general. Las otras acciones principales consisten en pulsar un control y enviar una de las búsquedas configuradas. El modelo elige entre las opciones que le proporciona el programa.

Antes de solicitar una acción, el agente comprueba si ha alcanzado su objetivo. Esta secuencia resulta útil cuando la dirección inicial lleva directamente al listado. La ejecución conserva las acciones intentadas, la vista sobre la que se tomaron y los posibles errores. Cuando una acción falla se utiliza esa información para orientar el paso siguiente. La configuración establece un máximo de veinte pasos para buscar la colección y presupuestos de veinte pasos para el consentimiento y la paginación.

El agente de consentimiento interviene al inicio. Distingue un aviso que impide usar la página de un enlace permanente a las preferencias. Una vez accesible el contenido, el control pasa al agente encargado de localizar registros.

== Detección y validación de colecciones

El programa busca elementos hermanos que compartan rol y secuencia de roles hijos. Así puede proponer como colección tanto filas de una tabla como tarjetas representadas por artículos. También reconoce secuencias contiguas de encabezado, descripción y enlace cuando el árbol de accesibilidad presenta los campos de varias tarjetas al mismo nivel. Se excluyen zonas de navegación y se conservan hasta doce grupos candidatos.

Para comparar grupos se muestran ejemplos del principio, centro y final. Una vez elegido un candidato, se vota sobre una muestra aleatoria sin reemplazo de hasta veinte elementos. A partir del quinto voto la consulta se detiene si una de las opciones supera el doble de votos de la otra. Se acepta el grupo cuando los votos favorables superan a los desfavorables. En caso de rechazo, el agente puede valorar el siguiente grupo.

#diagrama("navegacion", [Secuencia de observación, validación de la colección, compilación del localizador y comprobación del avance.]) <navegacion>

Una vez reconocida la colección, el compilador busca un localizador de Playwright que reproduzca la selección en el DOM. El criterio es la identidad de los miembros y su orden. Dos consultas que devuelven el mismo número de elementos pueden diferir en una tarjeta promocional o en la inclusión de resultados relacionados. La comprobación de pertenencia evita aceptar esa sustitución silenciosa.

Si la compilación falla, el programa todavía puede emitir los elementos descubiertos en la primera página. Cuando funciona, el localizador se resuelve de nuevo en el navegador y puede devolver una cantidad diferente de filas tras la actualización del listado.

#pagebreak(weak: true)
== Paginación y reutilización del recorrido

La paginación exige una acción que pueda repetirse. Un enlace al número dos es útil en la primera página y deja de serlo en la siguiente. El agente busca controles de avance o de carga adicional y comprueba que la acción incorpora registros nuevos a la colección ya localizada. Para juzgar la transición recibe la acción, las direcciones anterior y posterior y ejemplos de los extremos del listado en cada estado.

Cuando cambia la dirección durante el descubrimiento, el agente ensaya un avance adicional y trata de restaurar la página anterior. Si el historial del navegador devuelve contenido desactualizado, se vuelve a abrir la dirección de la segunda página. La comprobación final compara la dirección y los registros recuperados. Durante la reproducción se exige que el control sea único, esté habilitado y produzca algún registro nuevo. La configuración limita el recorrido a veinte páginas.

Las acciones de consentimiento, los pasos para alcanzar el listado, el localizador y la acción de avance se pueden serializar en JSON. La clave del recorrido depende de la dirección inicial, la descripción, la definición, las exclusiones y las consultas. Esto permite distinguir dos objetivos de búsqueda diferentes en el mismo sitio.

Los tres recorridos conservados ilustran la diversidad de estructuras. La BDNS utiliza filas de una tabla y registra una acción sobre el botón «Autorizar». El portal de Castilla y León reúne elementos de lista. El europeo utiliza tarjetas de resultados. Los tres archivos tienen el campo de paginación vacío. En esa situación la entrada principal vuelve a ejecutar el descubrimiento. La prueba de reproducción con avance se realiza sobre una página controlada que contiene tres estados del listado.

== De la tarjeta a las fuentes enlazadas

Para construir el resumen se recorren las etiquetas y valores de la tarjeta, se normalizan los espacios y se eliminan repeticiones conservando el orden de aparición. Este texto mantiene lo publicado en el listado. Su papel en la búsqueda es representar de forma compacta cada oportunidad antes de consultar condiciones extensas.

El primer destino de la fila se resuelve respecto a la dirección del navegador. La página de detalle se analiza con Beautiful Soup. Los encabezados delimitan secciones y se conservan nivel, orden y ancla cuando están disponibles. El tratamiento de tablas introduce separadores entre celdas y saltos entre filas. Los enlaces a documentos se asocian a las secciones donde aparecen. Esta asociación se utilizará en el experimento de selección jerárquica.

En los PDF, pypdf extrae el texto página a página y mantiene la numeración desde uno. En los DOCX, python-docx recorre los párrafos y las tablas en el orden del cuerpo del documento. Los errores de lectura de un anexo se registran para poder continuar con los demás. Cuando el mismo archivo aparece en varias fichas se reconoce por la huella SHA-256 de sus bytes, lo que permite compartir su texto y sus vectores.

#pagebreak(weak: true)
== Identidad y actualización de los registros

El almacenamiento distingue la identidad del registro, la del documento y la posición de cada fragmento. Una ficha con dirección propia se identifica por el par formado por el portal de origen y la dirección de detalle. Si falta esta última se utiliza el origen junto con el resumen identificado por su huella MD5. En este caso, una variación del resumen puede dar lugar a una entrada nueva.

#figure(table(
  columns: (1.04fr, 1.42fr, 1.5fr),
  table.header([Unidad], [Relación conservada], [Uso posterior]),
  [Registro], [Origen, detalle y resumen], [Recuperación de candidatos],
  [Sección], [Registro, sección superior, nivel y posición], [Localización de reglas en la ficha],
  [Documento], [Huella, URL, título y secciones de origen], [Reutilización de un anexo común],
  [Fragmento], [Texto, vector y posición en sección o documento], [Recuperación y cita por página],
  [Metadatos], [Campos y evidencias asociados al registro], [Evaluación de condiciones],
), caption: [Unidades de almacenamiento y relaciones utilizadas en la consulta.])

La actualización del resumen invalida los metadatos anteriores. Si se ha recuperado el detalle, las secciones se sustituyen dentro de la transacción de escritura. El enriquecimiento se ejecuta después. Antes de guardar el resultado, el proceso bloquea la fila y comprueba que el resumen y las secciones coinciden con la versión leída. Una modificación durante la inferencia interrumpe la escritura de esos metadatos.

Esta separación tiene una consecuencia para la aplicación. Una pregunta elaborada a partir de una condición anterior puede quedar desactualizada al cambiar la convocatoria. El identificador de condición incorpora su contenido y la regeneración del cuestionario vuelve a establecer las relaciones con las evidencias vigentes.
