= Conclusiones y trabajo futuro <conclusiones>

== Respuestas a las preguntas de investigación

*PI1. ¿Cómo puede un agente reconocer listados en distintos portales, reutilizar el recorrido y detectar cambios en la estructura de las páginas?*

El agente compiló un localizador válido para cada listado en directo. Recuperó las 120 fichas visibles en el orden de referencia, sin omisiones ni añadidos (10 de UKRI, 100 de BDNS y 10 de Research Ireland).

Aunque la prueba se limitó al descubrimiento inicial, Crawlstr también comprueba que el listado siga visible y que cada avance aporte registros nuevos al reutilizar un recorrido. Queda por medir en estos portales con qué frecuencia funciona el recorrido guardado, qué proporción de las fichas de páginas sucesivas se recupera y qué cambios estructurales detectan esas comprobaciones.

*PI2. ¿Cómo influyen la división del texto y la selección de fragmentos en la recuperación de requisitos de elegibilidad en fichas y anexos extensos?*

En la #link(<res-localizacion>)[prueba con 12 fichas], solo 3 de los 12 pasajes de referencia llegaron al extractor con la consulta habitual. La elección de los fragmentos condicionó además la lectura de los anexos, ya que el sistema sigue los enlaces de las secciones elegidas. En la #link(<res-fuentes>)[comparación documental], esos enlaces permitieron pasar de instrucciones generales a condiciones concretas de participación.

Con los pasajes de referencia ya localizados, la #link(<res-evidencias>)[extracción de evidencias] conservó las 25 oraciones pertinentes y redujo de 37 a 28 las que debía revisar el lector. La coincidencia exacta fue baja porque algunos bloques reunían varios requisitos. El lector podía consultar las condiciones completas, aunque evaluarlas por separado seguía siendo difícil.

*PI3. ¿Hasta qué punto la verificación de citas evita que el sistema responda sin respaldo documental o interprete mal una condición?*

El sistema se abstuvo en la mayoría de las consultas sin respaldo documental. Cuando faltaba el dato solicitado, dejó sin responder 7 de las 8 preguntas del #link(<res-consulta>)[banco inicial] y 10 de las 12 de la #link(<panel-consulta>)[comparación entre fuentes].

El límite de la verificación se hizo patente al revisar una respuesta que convertía un presupuesto mínimo en un máximo. La respuesta había superado la verificación, pero al comparar la respuesta con el pasaje original se comprobó que la interpretación invertía el sentido de la condición.

#pagebreak(weak: true)
== Balance del trabajo

Los resultados respaldan parcialmente la #link(<preguntas>)[hipótesis] porque el prototipo permite ordenar convocatorias y volver desde una cita al texto original, aunque la cobertura depende de la estructura del listado. La valoración del perfil puede incluso alterar una recomendación acertada, como ocurrió en la #link(<res-orden>)[prueba inicial] cuando la elegibilidad desplazó tres referencias del primer al segundo puesto.

#figure(table(
  columns: (0.85fr, 2.4fr, 1fr),
  inset: (x: 4pt, y: 4pt),
  table.header([Objetivo], [Resultados frente a los mínimos], [Balance]),
  [OE1. Rastreo], [Coincidencia exacta en 3/3 listados en directo y 120/120 fichas.], [Alcanzado],
  [OE2. Origen], [En todos los fragmentos se identificaron la ficha de origen y la posición del texto.], [Alcanzado],
  [OE3. Extracción], [Se conservaron 24/31 oraciones pertinentes (77,4 %) y hubo 0/28 repeticiones. La F1 de atributos fue del 29,9 %, por debajo del 70 %.], [Parcialmente alcanzado],
  [OE4. Prioridad], [12/12 primeros puestos y pregunta vinculada en 381/387 casos. 50 % de acierto en elegibilidad, sin confundir cumplimiento e incumplimiento.], [Parcialmente alcanzado],
  [OE5. Consulta], [47/47 citas literales. Se acertaron 10/12 respuestas y hubo 10/12 abstenciones correctas (83,3 % en ambos grupos).], [Alcanzado],
), caption: [Cumplimiento de los cinco objetivos específicos.])

Se completaron los tres hitos de la #link(<plan>)[planificación] con dos cambios de diseño que permitieron reutilizar los recorridos de los portales y ejecutar modelos compactos en CPU.

== Trabajo futuro <futuro>

*Comparación con la búsqueda manual.* Los solicitantes realizarían tareas equivalentes con y sin asistencia para comparar el tiempo de análisis y la calidad de la selección frente a una referencia común.

*Comparación de modelos de lenguaje.* Para estudiar las #link(<limites>)[limitaciones de la configuración local] se sustituiría cada modelo por otro mayor de la misma familia que admita las mismas tareas.

- *Elegibilidad.* Con los mismos perfiles y requisitos se comprobaría si el modelo resuelve más casos con datos suficientes sin aumentar los rechazos incorrectos.
- *Consulta documental.* Para distinguir cuántos errores se generan y cuántos se detectan, se compararía primero a varios generadores con un mismo verificador y después se presentarían las mismas afirmaciones y citas a distintos verificadores.

Se mediría el coste en memoria y tiempo para decidir si conviene reservar el modelo mayor para casos dudosos.

#pagebreak(weak: true)
*Comparación de modelos multilingües.* Se repetirían las consultas en castellano, catalán, euskera e inglés con distintos modelos de representación. Para cada uno se reconstruiría el índice con los mismos documentos y se mediría la posición de la convocatoria y del pasaje que contiene el requisito.

Después se entregarían los mismos pasajes anotados a distintos modelos de decisión para comprobar qué proporción de los requisitos conserva cada uno en cada lengua.

*Ajuste fino con QLoRA.* Para ajustar el modelo de elegibilidad se podrían construir grupos de perfiles que difirieran en un solo dato. Ante un límite de gasto, por ejemplo, un perfil declararía el importe exacto permitido, otro lo superaría y un tercero omitiría la cantidad. Con ese único cambio se podría enseñar al modelo a distinguir el cumplimiento del incumplimiento y de la falta de información.

QLoRA mantiene cuantizados los pesos del modelo base y entrena pequeños adaptadores @dettmers2023qlora. Esta técnica reduce la memoria necesaria para el ajuste y permite explorar el entrenamiento de modelos compactos en una GPU de consumo. El experimento compararía el modelo original y el ajustado sobre convocatorias reservadas para la prueba, con especial atención a los falsos incumplimientos y a los requisitos que quedan pendientes.

*Verificación de condiciones numéricas.* Una forma de reducir los errores de interpretación sería combinar la lectura del modelo con una comprobación aritmética. Una vez que el modelo identificara la cantidad, la unidad, el concepto y el sentido de la desigualdad, el programa comprobaría si la respuesta conserva esa relación.

Una prueba directa consistiría en mantener fija la cifra y cambiar únicamente «superior a» por «inferior a» o «al menos». El verificador debería detectar tanto el cambio de sentido como la diferencia entre incluir y excluir el valor límite.

*Lectura de anexos escaneados.* En las páginas que carecen de texto extraíble se podría activar el reconocimiento óptico y guardar la posición de cada bloque para que la cita permitiera abrir la imagen original. Al evaluar el resultado interesaría comprobar si los importes y porcentajes siguen asociados a sus encabezados.
