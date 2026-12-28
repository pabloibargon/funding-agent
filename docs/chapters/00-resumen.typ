#let resumen = [
Una convocatoria puede anunciarse en una tarjeta de resultados, precisar los destinatarios en una ficha y remitir a un anexo para las excepciones. En ese recorrido resulta fácil perder la relación entre una condición y el texto que la justifica. Este trabajo estudia cómo conservarla al automatizar la búsqueda de financiación pública para proyectos de investigación e innovación.

El sistema consta de dos componentes escritos en Python. Mientras Crawlstr identifica colecciones en el navegador, organiza fichas y documentos y extrae evidencias con su procedencia, Funding Agent utiliza esa información para comparar las oportunidades con el perfil de una entidad, pedir aclaraciones sobre requisitos pendientes y comprobar las citas de cada respuesta.

Al buscar entre 494 resúmenes en 96 consultas en castellano, inglés, catalán y euskera, el método vectorial situó la referencia en primer lugar en 73 casos, frente a 39 con BM25. La ventaja se mantuvo al equilibrar la representación de seis fuentes, con 43 y 19 aciertos en 72 búsquedas, respectivamente. Aunque el extractor recuperó las 31 oraciones pertinentes al recibir los pasajes de referencia, el filtro solo conservó 24. De los 24 casos con datos suficientes para valorar la elegibilidad, el sistema resolvió 12 correctamente y dejó el resto pendiente. Se abstuvo en 10 de las 12 preguntas sin respaldo, pero llegó a invertir el sentido de un umbral pese a citar el texto correcto, lo que ilustra la importancia de comprobar las bases antes de decidir si participar.
]

#let abstract = [
#set text(lang: "en", region: "gb")
A funding opportunity may appear in a results list, describe eligible applicants on a separate page and refer to an annex for exceptions. This thesis explores how to preserve the link between a requirement and its source when automating the search for research and innovation funding.

Two Python components implement the workflow. Crawlstr identifies collections in a browser, organises web pages and documents, and extracts statements with their provenance. Funding Agent compares opportunities against an applicant profile, requests further details to resolve outstanding conditions and checks the quotations supplied with each answer.

Across 96 queries in Spanish, English, Catalan and Basque over 494 summaries, vector retrieval ranked the target first in 73 cases, compared with 39 for BM25. This advantage persisted when six sources were equally represented, with 43 and 19 first-place results in 72 searches, respectively. Given the reference passages, the extractor retrieved all 31 relevant sentences, of which 24 survived filtering. Where the information was sufficient to assess eligibility, the system correctly resolved 12 cases and left the other 12 open. Although it abstained on ten of twelve questions with no supporting evidence, one answer reversed a threshold despite quoting the correct passage, illustrating why applicants still need to check the original terms.
]
