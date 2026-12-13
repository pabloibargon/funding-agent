= Discusión

== Qué errores llegan al solicitante

Los resultados permiten distinguir tres momentos en los que puede perderse una oportunidad. En la selección inicial, un rechazo puede impedir que se procese una colección. En la extracción, una omisión puede dejar fuera un requisito que cambiaría la valoración del perfil. En la consulta, la abstención puede ocultar un dato correcto que sigue siendo accesible en la fuente. Estos errores tienen consecuencias distintas y conviene priorizarlos según la posibilidad de recuperar la información.

La precisión del 90,9 % en aceptación individual podría sugerir un buen filtro de entrada. Sin embargo, aplicado de forma aislada a los 32 ejemplos habría descartado seis oportunidades. El uso de votos sobre una colección desplaza la decisión a un conjunto de registros. Esa estrategia resulta razonable en listados homogéneos. Cuando una página mezcla noticias y convocatorias, interesa conservar además una señal de incertidumbre por registro y revisar los casos cercanos a la frontera.

En la extracción, la diferencia entre reconocer una cifra y conservar su significado es especialmente visible en las intensidades. El 100 % de F1 con etiquetas fijas sobre los intervalos de porcentaje convive con una F1 del 44,4 % en la recuperación de hechos de financiación. Son tareas con ejemplos y referencias distintas. Consideradas juntas indican qué debería exigirse a una representación destinada a comparar ayudas. El importe o porcentaje tendría que permanecer asociado al beneficiario, al gasto y al carácter máximo o fijo de la cobertura.

== Qué aporta la estructura de los documentos

El experimento documental sugiere que las referencias de una ficha pueden ser más discriminativas que la frecuencia de uso de un archivo. Un manual general puede contener numerosos párrafos sobre elegibilidad y ocupar las primeras posiciones en una consulta semántica. El enlace situado bajo un encabezado sobre condiciones de participación aporta otra pista sobre la función del documento dentro de la convocatoria.

Ese razonamiento también explica la coincidencia entre los registros 117 y 118. Si las secciones elegidas remiten al mismo anexo y las consultas utilizan el mismo nombre de propiedad, el orden documental puede repetirse. Una siguiente iteración podría incorporar al texto de la consulta el identificador de la convocatoria y el encabezado del apartado, y conservar una parte del presupuesto para condiciones generales aplicables a todas las líneas.

#pagebreak(weak: true)
Hay otra consecuencia para la evaluación. Separar aleatoriamente por registro podría colocar los mismos pasajes en desarrollo y prueba. La coincidencia literal observada indica que la partición debería considerar qué anexos comparten los registros. Una separación por programa o por familias de documentos permitiría distinguir el comportamiento ante texto conocido del que se obtiene ante una fuente nueva.

== Coste de preguntar y coste de abstenerse

En el piloto, el estado indeterminado absorbió los cinco errores de clasificación. La incertidumbre preserva oportunidades que podrían interesar al usuario, pero añade trabajo cuando se intenta resolver una cuestión que no depende de él. Un horario de atención puede acabar formando parte del mínimo de confianza y limitar la puntuación del registro. Si el generador del cuestionario lo excluye por tratarse de información administrativa, la incertidumbre permanecerá aunque el usuario responda a todas las preguntas disponibles.

Esto sugiere separar la identificación de una obligación aplicable al solicitante de la evaluación de su cumplimiento. La primera pregunta sería si la evidencia plantea un requisito personal o del proyecto. Solo después tendría sentido buscar en el perfil los datos correspondientes. Para medir esta mejora convendría observar cuántas preguntas se formulan por cada condición resuelta y cuántos casos permanecen inciertos al agotar el cuestionario.

Algo parecido ocurre en la consulta documental. Descartar en conjunto una respuesta con una cita inválida protege frente a afirmaciones incompletas, pero puede eliminar otra afirmación útil. Una alternativa sería verificar cada frase y conservar únicamente las autónomas. Antes de aplicarla habría que comprobar si la frase descartada incluía una excepción que modifica las restantes. El ejemplo de la fecha de cierre permite diseñar una prueba específica para esa decisión.

#pagebreak(weak: true)
== Compromiso ético, sostenibilidad y diversidad

El acceso a información sobre financiación afecta a la capacidad de las entidades para iniciar proyectos de innovación. El vínculo con los Objetivos de Desarrollo Sostenible 8 y 9 se concreta aquí en dos decisiones de diseño. Se permite describir una idea en lenguaje natural, incluso cuando la entidad carece de un historial extenso de publicaciones, y se facilita la inspección de la fuente utilizada para recomendar una oportunidad. Para comprobar si estas medidas reducen barreras sería necesario observar su uso por entidades de tamaño y experiencia diferentes.

La diversidad lingüística también afecta a la distribución de los errores. De los ocho ejemplos positivos por idioma del banco ficticio, se rechazaron cuatro en español y dos en inglés. Los ejemplos de abreviaturas y las consultas entre idiomas ofrecen casos concretos para revisar. Una auditoría debería incluir terminología administrativa local y perfiles con diferentes grados de familiaridad con la financiación pública.

La sostenibilidad del rastreo empieza por el uso de los recursos de los portales. Crawlstr consulta las reglas de `robots.txt` por origen y conserva la política en la sesión. Ante una respuesta 404 o 410 interpreta que no se han publicado reglas. Otros errores de consulta producen una denegación. La configuración establece un intervalo de tres segundos entre interacciones del navegador. La reutilización de documentos y vectores reduce operaciones posteriores sobre contenido repetido.

Los datos del solicitante requieren un tratamiento distinto de los textos públicos. La interfaz mantiene respuestas y recomendaciones en la sesión de Streamlit. Los datos necesarios para la inferencia se envían a los servicios configurados. En un despliegue institucional convendría informar de los destinos de esos datos, limitar los detalles sensibles solicitados y acordar las condiciones de conservación de registros técnicos antes de admitir perfiles reales.

#pagebreak(weak: true)
== Limitaciones y amenazas a la validez

*Cobertura y vigencia.* Los recorridos guardados documentan estructuras observadas en tres portales. La prueba de paginación utiliza páginas controladas y la evaluación documental se concentra en material europeo. Queda por medir la estabilidad de los recorridos ante rediseños y su comportamiento continuado en CDTI y SPRI. La búsqueda de Funding Agent consulta el catálogo disponible sin excluir automáticamente convocatorias cerradas ni volver a clasificar los tipos de registro. La vigencia y las bases completas deben comprobarse en la publicación oficial.

*Representación de las fuentes.* La extracción de PDF depende de la capa de texto disponible. Los documentos escaneados, las tablas complejas y las condiciones partidas entre páginas pueden perder información. Los enlaces a una página o sección facilitan la revisión, pero no identifican necesariamente un artículo concreto. Una condición omitida en la extracción tampoco participa en la evaluación del perfil. El estado de elegibilidad expresa una estimación a partir del contenido disponible y carece de carácter oficial.

*Validez experimental.* El banco ficticio y el piloto permiten estudiar mecanismos de error concretos. Los contrastes por idioma son descriptivos. Los tres registros europeos comparten documentos y dos producen selecciones idénticas. Las valoraciones de utilidad proceden de una muestra exploratoria de diferencias y el archivo de valoraciones individuales original no acompaña a las trazas. La validación ampliada mide volumen, coincidencia y coste lógico. Falta una anotación independiente y exhaustiva para decidir qué estrategia documental ofrece mayor precisión y cobertura.

*Inferencia y generalización.* Las puntuaciones de los modelos se utilizan para tomar decisiones con umbrales configurados. Su calibración queda pendiente. La línea de base empleó una revisión anterior y un transporte de inferencia distinto. Las cachés compartidas impiden atribuir directamente los tiempos de red a cada alternativa. El número de decisiones permite analizar carga lógica, pero hace falta medir consumo energético, latencia y coste por separado.

*Evaluación de uso.* El piloto aísla la interpretación de condiciones y la respuesta a partir de un pasaje proporcionado. Quedan fuera la calidad del orden completo para perfiles reales, la fidelidad sobre consultas que requieren combinar varios anexos y la comparación con el trabajo manual. La hipótesis de reducción de tiempo y mejora de la selección sigue abierta. Para contrastarla se necesitarían perfiles y juicios de relevancia independientes, además de sesiones de búsqueda con y sin asistencia.
