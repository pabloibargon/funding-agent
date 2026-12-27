= Conclusiones y trabajo futuro <conclusiones>

== Respuestas a las preguntas de investigación

*PI1. ¿Cómo puede un agente reconocer listados en distintos portales, reutilizar el recorrido y detectar cambios en la estructura de las páginas?*

Crawlstr agrupa las fichas por su estructura y guarda el localizador y las acciones de navegación. En las #link(<res-nav>)[copias de los tres portales], el descubrimiento recuperó la colección completa de UKRI. Los selectores guardados recuperaron 38 de las 46 fichas, incluidas las 30 de las tres páginas de UKRI. En Wellcome permitieron recuperar las seis fichas incluso cuando falló el nuevo descubrimiento.

El navegador detectó los tres cambios que invalidaban los selectores. El caso de SPRI muestra un fallo más difícil de reconocer. El selector seguía devolviendo dos ayudas válidas, aunque otras ocho quedaban fuera de su alcance.

*PI2. ¿Cómo influyen la división del texto y la selección de fragmentos en la recuperación de requisitos de elegibilidad en fichas y anexos extensos?*

La elección de los fragmentos fue decisiva para recuperar los requisitos. En la #link(<res-localizacion>)[prueba con doce fichas], solo tres de los doce pasajes de referencia llegaron al extractor con la consulta habitual. La selección también determina qué anexos se leen, ya que el sistema sigue los enlaces de las secciones elegidas. En la #link(<res-fuentes>)[comparación documental], seguir esos enlaces permitió pasar de instrucciones generales a condiciones concretas de participación.

Al dividir el texto, el reto fue conservar el contexto de cada obligación sin mezclarla con otras. En la #link(<res-evidencias>)[prueba con pasajes ya seleccionados], los bloques finales conservaron las 25 oraciones pertinentes, pero algunos reunían varios requisitos. Evaluarlos juntos dificulta reconocer que el perfil cumple uno y deja otro pendiente.

*PI3. ¿Hasta qué punto la verificación de citas evita que el sistema responda sin respaldo documental o interprete mal una condición?*

El sistema se abstuvo en la mayoría de las consultas sin respaldo documental. Cuando faltaba el dato solicitado, dejó sin responder siete de las ocho preguntas del #link(<res-consulta>)[banco inicial] y diez de las doce de la #link(<panel-consulta>)[comparación entre fuentes].

Una cita correcta, por sí sola, no garantiza que la respuesta respete el sentido de la condición. El verificador aceptó una respuesta que convertía un presupuesto mínimo en un máximo. El error se detectó al contrastar la respuesta con el pasaje citado durante la revisión de los resultados.

#pagebreak(weak: true)
== Balance del trabajo

Los resultados respaldan parcialmente la #link(<preguntas>)[hipótesis]. El prototipo permite ordenar convocatorias y volver desde una cita al texto original. La cobertura depende de la estructura del listado y la valoración del perfil puede alterar una recomendación acertada. En la #link(<res-orden>)[prueba inicial], la elegibilidad desplazó tres referencias del primer al segundo puesto.

#figure(table(
  columns: (0.9fr, 2.45fr, 0.9fr),
  inset: (x: 4pt, y: 4pt),
  table.header([Objetivo], [Resultados frente a los mínimos], [Balance]),
  [OE1. Rastreo], [Solo UKRI alcanzó el 90 % en ambas fases. Se detectaron 3/3 cambios sin falsas alarmas.], [No alcanzado],
  [OE2. Origen], [El 100 % de las 24 649 asociaciones conservó la procedencia y la posición.], [Alcanzado],
  [OE3. Extracción], [F1 del 29,9 % y 24/31 oraciones conservadas (77,4 %), por debajo del 80 %. Cero repeticiones en 28 apariciones.], [No alcanzado],
  [OE4. Prioridad], [12/12 primeros puestos y pregunta vinculada en 381/387 casos. La elegibilidad acertó en 24/48 casos (50 %).], [No alcanzado],
  [OE5. Consulta], [47/47 citas verificadas. Acierto y abstención de 10/12 cada uno (83,3 %), por debajo del 90 %.], [No alcanzado],
), caption: [Cumplimiento de los cinco objetivos específicos.])

Se completaron los tres hitos de la #link(<plan>)[planificación]. Los recorridos reutilizables sustituyeron a los adaptadores específicos de cada portal y los modelos compactos permitieron ejecutar el proceso en CPU.

== Trabajo futuro <futuro>

*Comparación con la búsqueda manual.* Se compararía el trabajo con y sin asistencia mediante tareas equivalentes realizadas por solicitantes. Se medirían el tiempo de análisis y la calidad de la selección con una referencia común.

*Comparación con modelos de lenguaje más capaces.* La arquitectura permite sustituir cada modelo por separado. Para estudiar las #link(<limites>)[limitaciones de la configuración local], se repetirían las pruebas con modelos de mayor tamaño de la misma familia, siempre que admitan las mismas tareas.

- *Elegibilidad.* Se entregarían a cada modelo los mismos perfiles y requisitos. Interesa comprobar si resuelve más casos con datos suficientes sin aumentar los rechazos incorrectos.
- *Consulta documental.* Primero se cambiaría el generador manteniendo fijo el verificador. Después se presentarían las mismas afirmaciones y citas a distintos verificadores. Así se podría medir por separado cuántos errores se generan y cuántos se detectan.

Se mediría el coste en memoria y tiempo para decidir si conviene reservar el modelo mayor para casos dudosos.

#pagebreak(weak: true)
*Comparación de modelos multilingües.* Se repetirían las consultas en castellano, catalán, euskera e inglés con distintos modelos de representación. Para cada uno se reconstruiría el índice con los mismos documentos y se mediría la posición de la convocatoria y del pasaje que contiene el requisito.

Después se entregarían los mismos pasajes anotados a distintos modelos de decisión para comprobar qué proporción de los requisitos conserva cada uno en cada lengua.

*Ajuste fino con QLoRA.* Las decisiones de elegibilidad ofrecen un punto de partida concreto para el ajuste. El conjunto de entrenamiento podría incluir pares de perfiles que difieran en un solo dato. Por ejemplo, ante un límite de gasto, un perfil declararía el importe exacto permitido, otro lo superaría y un tercero omitiría la cantidad. La respuesta esperada cambiaría con ese único dato.

QLoRA mantiene cuantizados los pesos del modelo base y entrena pequeños adaptadores @dettmers2023qlora. Esta técnica reduce la memoria necesaria para el ajuste y permite explorar el entrenamiento de modelos compactos en una GPU de consumo. El experimento compararía el modelo original y el ajustado sobre convocatorias reservadas para la prueba, con especial atención a los falsos incumplimientos y a los requisitos que quedan pendientes.

*Verificación de condiciones numéricas.* Para reducir los errores de interpretación se podría combinar el modelo de lenguaje con una comprobación aritmética. El modelo identificaría la cantidad, la unidad, el concepto al que se aplica y el sentido de la desigualdad. El programa comprobaría después que la respuesta conserva esa relación.

Una prueba directa consistiría en mantener fija la cifra y cambiar únicamente «superior a» por «inferior a» o «al menos». El verificador debería detectar tanto el cambio de sentido como la diferencia entre incluir y excluir el valor límite.

*Lectura de anexos escaneados.* El reconocimiento óptico podría activarse en las páginas que carecen de texto extraíble. Conservar la página y la posición de cada bloque permitiría abrir la imagen original desde la cita. La evaluación comprobaría si los importes, los porcentajes y sus encabezados permanecen asociados después del reconocimiento.
