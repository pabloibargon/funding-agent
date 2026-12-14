#import "../assets/figuras.typ": captura
= Interfaz de la aplicación <interfaz>

Las capturas de Funding Agent muestran una sesión en Streamlit con el perfil ficticio de una empresa británica que busca financiación para reducir el consumo eléctrico de los modelos de inteligencia artificial.

== Perfil y cuestionario

La empresa describe el proyecto en texto libre. En el cuestionario indica que está registrada en el Reino Unido y que se presenta por cuenta propia.

#captura("perfil", [Descripción del proyecto y respuestas al cuestionario inicial.])

#pagebreak(weak: true)
En esta sesión se seleccionan diez candidatas. Las #link(<seguimiento>)[preguntas de seguimiento] aclaran el tamaño de la empresa y cómo prevé comercializar el programa.

#captura("seguimiento", [Preguntas de seguimiento para precisar las características de la solicitud.])

== Resultados y evidencias

La empresa selecciona la segunda recomendación, una ayuda de Innovate UK para mejorar la eficiencia energética de los sistemas de IA. Su puntuación es de 0,712 y aparece como preliminarmente elegible.

#captura("resultados", [Convocatorias ordenadas por puntuación y selector de recomendaciones.], ancho: 92%)

#pagebreak(weak: true)
La ficha explica la #link(<orden>)[valoración preliminar]. La empresa cumple el requisito relativo al tipo de entidad. La exigencia dirigida a organismos de investigación no le corresponde. Solo queda por comprobar el importe que quiere solicitar.

#captura("detalle", [Ficha de Innovate UK y evidencias que sustentan la evaluación de cada requisito.])

#pagebreak(weak: true)
== Consulta de la convocatoria <ej-consulta>

Para aclarar la condición pendiente, la empresa pregunta cuánto puede solicitar para un estudio de viabilidad en la primera fase. La aplicación indica un intervalo de 100.000 a 500.000 libras y distingue esa cuantía de los 32 millones de libras del presupuesto global. Cada afirmación lleva una referencia numerada. En este caso, el sistema advierte de que la respuesta es parcial.

#captura("consulta", [Consulta sobre la financiación de la primera fase y respuesta con referencias.])

La primera referencia permite comprobar el intervalo en el texto original. El límite de tres millones de libras corresponde al prototipado de la segunda fase. El enlace abre la #link("https://www.ukri.org/opportunity/increasing-energy-efficiency-of-ai-systems-strand-one/")[ficha de UKRI].

#captura("cita", [Pasaje del apartado «Eligibility summary» y enlace a la ficha de UKRI.])
