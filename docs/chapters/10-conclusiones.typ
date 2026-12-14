= Conclusiones y trabajo futuro <conclusiones>

La principal aportación del prototipo es que permite recorrer una recomendación en sentido inverso. El solicitante puede partir de una valoración, identificar la condición que la motivó y abrir el pasaje original para comprobar cómo se aplica a su proyecto.

== Respuestas a las preguntas de investigación

*PI1. Adaptación a los portales.* El agente elige una colección y el navegador convierte esa elección en un localizador reutilizable. Las #link(<res-nav>)[pruebas de navegación] mostraron que comprobar la identidad y el orden de los registros permite descartar selecciones erróneas del tamaño correcto. El mismo patrón recuperó nuevos registros tras una recarga. Si el listado deja de aparecer o el avance no aporta registros nuevos, el #link(<reutilizar>)[control del recorrido] detecta el problema.

*PI2. Recuperación de requisitos.* En la #link(<panel-rec>)[comparación entre seis fuentes], la búsqueda vectorial situó el objetivo en primer lugar en 43 de 72 consultas, frente a 19 con BM25. Una vez proporcionado el pasaje, el extractor conservó las 31 oraciones pertinentes y el filtro descartó siete. Seis procedían de SPRI. En ese portal, mejorar la búsqueda por sí sola dejaría sin resolver la pérdida de requisitos durante el filtrado.

*PI3. Verificación de respuestas.* El sistema se abstuvo en siete de las ocho preguntas sin respaldo del #link(<res-consulta>)[banco inicial] y en diez de las doce del #link(<panel-consulta>)[panel de seis fuentes]. Una respuesta invirtió el sentido de un umbral pese a citar el pasaje correcto. La cita permitió detectar el error al revisar la respuesta.

== Balance del trabajo

La recuperación temática fue más consistente que la valoración del perfil. En el #link(<res-orden>)[ensayo británico], ponderar la elegibilidad desplazó tres referencias del primer al segundo puesto. En el panel de seis fuentes las doce referencias conservaron el primero, aunque el sistema solo acertó en 24 de 48 decisiones por condición. Una buena posición en la lista puede ocultar un error al interpretar un requisito.

Se cumplieron los tres hitos de la #link(<plan>)[planificación] relativos al catálogo, la recomendación y la consulta. El principal cambio consistió en sustituir los adaptadores previstos por recorridos reutilizables. Los modelos compactos permitieron ejecutar los ensayos en CPU. La comprobación del índice reveló un coste de mantenimiento adicional. Dos vectores de la misma dimensión pueden ser incompatibles. Registrar la versión del modelo y la preparación del texto permitiría decidir cuándo reconstruirlos.

#pagebreak(weak: true)
== Trabajo futuro <futuro>

A partir de las #link(<limites>)[limitaciones observadas], se proponen cuatro líneas de trabajo.

+ *Anotar convocatorias completas.* Para cada perfil se identificarían los requisitos aplicables, los pasajes que los justifican y los datos que faltan para decidir. Una segunda persona revisaría los casos dudosos. Separar las muestras por familia documental y fecha evitaría evaluar el sistema con plantillas ya conocidas.
+ *Relacionar cada valor con su contexto.* Una fecha debe quedar vinculada a su fase y un porcentaje a la categoría de gasto correspondiente. Para recuperar esos datos se podrían combinar términos literales, similitud vectorial y encabezados, manteniendo fijo el número de pasajes.
+ *Comparar modelos en catalán y euskera.* Los modelos compactos permiten explorar ajustes con ejemplos anotados. QLoRA reduce la memoria necesaria mediante cuantización y adaptadores @dettmers2023qlora. Según el modelo y la longitud de los textos, el ajuste podría realizarse en una GPU de consumo. Conviene medir el coste y la mejora en cada tarea con ejemplos independientes. Un cambio de modelo vectorial requiere reconstruir el índice.
+ *Medir la utilidad para el solicitante.* Cada participante resolvería dos tareas comparables, una manual y otra con asistencia. Se alternaría el orden y se registrarían el tiempo hasta obtener una lista justificada, las ayudas omitidas, las recomendaciones incompatibles y las citas consultadas.

Para la #link(<inicio>)[cooperativa del ejemplo inicial], la prueba decisiva sería saber si puede solicitar la compra de sensores por su cuenta o si necesita formar un consorcio. La respuesta útil identifica quién debe coordinarlo y muestra dónde lo exigen las bases.
