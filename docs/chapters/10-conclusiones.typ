= Conclusiones y trabajo futuro <conclusiones>

== Respuestas a las preguntas de investigación

*PI1. ¿Cómo puede un agente reconocer listados en distintos portales, reutilizar el recorrido y detectar cambios en la estructura de las páginas?*

La estructura repetida de las fichas permite a Crawlstr construir un rastreador para cada portal durante la primera visita. El agente agrupa los elementos que comparten esa estructura y el modelo elige el grupo de convocatorias. Tras comprobar que el localizador recupera las fichas en el orden correcto, el agente lo guarda junto con las acciones de navegación.

A partir de entonces, el navegador puede incorporar nuevas convocatorias sin consultar de nuevo al modelo. En cada actualización #link(<reutilizar>)[comprueba que el recorrido sigue funcionando]. Si el listado desaparece o la paginación deja de aportar registros nuevos, la extracción se detiene.

*PI2. ¿Cómo influyen la división del texto y la selección de fragmentos en la recuperación de requisitos de elegibilidad en fichas y anexos extensos?*

La elección de los fragmentos fue decisiva para recuperar los requisitos. En la #link(<res-localizacion>)[prueba con doce fichas], solo tres de los doce pasajes de referencia llegaron al extractor con la consulta habitual. La selección también determina qué anexos se leen, ya que el sistema sigue los enlaces de las secciones elegidas. En la #link(<res-fuentes>)[comparación documental], seguir esos enlaces permitió pasar de instrucciones generales a condiciones concretas de participación.

Al dividir el texto, el reto fue conservar el contexto de cada obligación sin mezclarla con otras. En la #link(<res-evidencias>)[prueba con pasajes ya seleccionados], los bloques finales conservaron las 25 oraciones pertinentes, pero algunos reunían varios requisitos. Evaluarlos juntos dificulta reconocer que el perfil cumple uno y deja otro pendiente.

*PI3. ¿Hasta qué punto la verificación de citas evita que el sistema responda sin respaldo documental o interprete mal una condición?*

El sistema se abstuvo en la mayoría de las consultas sin respaldo documental. Cuando faltaba el dato solicitado, dejó sin responder siete de las ocho preguntas del #link(<res-consulta>)[banco inicial] y diez de las doce de la #link(<panel-consulta>)[comparación entre fuentes].

Una cita correcta, por sí sola, no garantiza que la respuesta respete el sentido de la condición. El verificador aceptó una respuesta que convertía un presupuesto mínimo en un máximo. El error se detectó al contrastar la respuesta con el pasaje citado durante la revisión de los resultados.

#pagebreak(weak: true)
== Balance del trabajo

El prototipo reúne en un mismo recorrido la búsqueda de financiación, la evaluación del perfil y la consulta de las bases. La principal aportación es que el solicitante puede revisar una recomendación en sentido inverso. Desde la valoración de una convocatoria puede identificar el requisito que la motivó y abrir el pasaje que lo sustenta.

La *búsqueda temática* fue la parte más consistente de la recomendación. En el catálogo de 494 fichas, el método vectorial situó la convocatoria de referencia en primer lugar en 43 de las 72 consultas del #link(<panel-rec>)[panel de seis fuentes]. La búsqueda por términos lo consiguió en 19.

La *evaluación del perfil* fue el punto más débil. En la #link(<res-orden>)[prueba de ordenación], incorporar la elegibilidad desplazó tres referencias del primer al segundo puesto. La capacidad del modelo compacto para interpretar requisitos compuestos es una de las posibles causas de estos errores.

Se completaron los tres hitos de la #link(<plan>)[planificación]. El principal cambio de diseño consistió en sustituir los adaptadores específicos de cada portal por recorridos reutilizables. Los modelos compactos permitieron ejecutar el proceso en CPU.

La #link(<preguntas>)[hipótesis inicial] plantea que la asistencia puede reducir el tiempo de análisis y mejorar la selección frente a la búsqueda manual. Los ensayos demuestran que se pueden automatizar la localización de convocatorias y la recuperación de pasajes. Cuantificar el ahorro de tiempo exige comparar ambas formas de trabajo con solicitantes que resuelvan las mismas tareas.

== Trabajo futuro <futuro>

*Comparación con modelos de lenguaje más capaces.* La arquitectura permite sustituir cada modelo por separado. Para estudiar las #link(<limites>)[limitaciones de la configuración local], se repetirían las pruebas con modelos de mayor tamaño de la misma familia, siempre que admitan las mismas tareas.

- *Elegibilidad.* Se entregarían a cada modelo los mismos perfiles y requisitos. Interesa comprobar si resuelve más casos con datos suficientes sin aumentar los rechazos incorrectos.
- *Consulta documental.* Primero se cambiaría el generador manteniendo fijo el verificador. Después se presentarían las mismas afirmaciones y citas a distintos verificadores. Así se podría medir por separado cuántos errores se generan y cuántos se detectan.

En ambos ensayos se medirían también la memoria y el tiempo de respuesta. Con esos datos se podría decidir si conviene reservar el modelo de mayor tamaño para revisar los casos dudosos.

#pagebreak(weak: true)
*Comparación de modelos multilingües.* Se repetirían las consultas en castellano, catalán, euskera e inglés con distintos modelos de representación. Para cada uno se reconstruiría el índice con los mismos documentos y se mediría la posición de la convocatoria y del pasaje que contiene el requisito.

Después se entregarían los mismos pasajes anotados a distintos modelos de decisión para comprobar qué proporción de los requisitos conserva cada uno en cada lengua.

*Ajuste fino con QLoRA.* Las decisiones de elegibilidad ofrecen un punto de partida concreto para el ajuste. El conjunto de entrenamiento podría incluir pares de perfiles que difieran en un solo dato. Por ejemplo, ante un límite de gasto, un perfil declararía el importe exacto permitido, otro lo superaría y un tercero omitiría la cantidad. La respuesta esperada cambiaría con ese único dato.

QLoRA mantiene cuantizados los pesos del modelo base y entrena pequeños adaptadores @dettmers2023qlora. Esta técnica reduce la memoria necesaria para el ajuste y permite explorar el entrenamiento de modelos compactos en una GPU de consumo. El experimento compararía el modelo original y el ajustado sobre convocatorias reservadas para la prueba, con especial atención a los falsos incumplimientos y a los requisitos que quedan pendientes.

*Verificación de condiciones numéricas.* Para reducir los errores de interpretación se podría combinar el modelo de lenguaje con una comprobación aritmética. El modelo identificaría la cantidad, la unidad, el concepto al que se aplica y el sentido de la desigualdad. El programa comprobaría después que la respuesta conserva esa relación.

Una prueba directa consistiría en mantener fija la cifra y cambiar únicamente «superior a» por «inferior a» o «al menos». El verificador debería detectar tanto el cambio de sentido como la diferencia entre incluir y excluir el valor límite.

*Lectura de anexos escaneados.* El reconocimiento óptico podría activarse en las páginas que carecen de texto extraíble. Conservar la página y la posición de cada bloque permitiría abrir la imagen original desde la cita. La evaluación comprobaría si los importes, los porcentajes y sus encabezados permanecen asociados después del reconocimiento.
