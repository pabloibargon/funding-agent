#import "../assets/figuras.typ": captura
= Interfaz de la aplicación

Las capturas de Funding Agent muestran una sesión en Streamlit con el perfil ficticio de una empresa británica que busca financiación para reducir el consumo eléctrico de los modelos de inteligencia artificial.

== Perfil y cuestionario

La empresa describe el proyecto en texto libre. En el cuestionario indica que está registrada en el Reino Unido y que se presenta por cuenta propia.

#captura("perfil", [Descripción del proyecto y respuestas al cuestionario inicial.])

#pagebreak(weak: true)
En esta sesión se evalúan las diez convocatorias más afines. La empresa precisa su tamaño y cómo prevé comercializar el programa. Con estos datos se revisan las diez candidatas.

#captura("seguimiento", [Preguntas de seguimiento para precisar las características de la solicitud.])

== Resultados y evidencias

La empresa selecciona la segunda recomendación, una ayuda de Innovate UK para mejorar la eficiencia energética de los sistemas de IA. Su puntuación es de 0,712 y aparece como preliminarmente elegible.

#captura("resultados", [Convocatorias ordenadas por puntuación y selector de recomendaciones.], ancho: 90%)

#pagebreak(weak: true)
La ficha muestra qué queda pendiente para completar la evaluación. La aplicación considera que la empresa cumple el requisito relativo al tipo de entidad y que la exigencia dirigida a organismos de investigación no le resulta aplicable. Sin embargo, la empresa aún no ha indicado cuánto quiere solicitar. La condición relativa al importe queda indeterminada y el estado general es preliminarmente elegible. El aviso muestra cuántas condiciones siguen pendientes.

#captura("detalle", [Ficha de Innovate UK y evidencias que sustentan la evaluación de cada requisito.])

#pagebreak(weak: true)
== Consulta de la convocatoria

Para aclarar la condición pendiente, la empresa pregunta cuánto puede solicitar para un estudio de viabilidad en la primera fase. La aplicación indica un intervalo de 100.000 a 500.000 libras y distingue esa cuantía de los 32 millones de libras del presupuesto global. Cada afirmación lleva una referencia numerada. En este caso, el sistema advierte de que la respuesta es parcial.

#captura("consulta", [Consulta sobre la financiación de la primera fase y respuesta con referencias.])

Al desplegar la primera referencia, la empresa puede comprobar el intervalo en el texto original. El pasaje también aclara que el límite de tres millones de libras corresponde al prototipado de la segunda fase. El enlace permite consultar la ficha completa en el portal de UKRI.

#captura("cita", [Pasaje del apartado «Eligibility summary» y enlace a la ficha de UKRI.])
