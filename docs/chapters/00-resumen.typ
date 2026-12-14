#heading(numbering: none, outlined: false)[Resumen]

Una convocatoria puede anunciarse en una tarjeta de resultados, precisar los destinatarios en una ficha y remitir a un anexo para las excepciones. En ese recorrido resulta fácil perder la relación entre una condición y el texto que la justifica. Este trabajo estudia cómo conservarla al automatizar la búsqueda de financiación pública para proyectos de investigación e innovación.

Se han desarrollado dos componentes en Python. Crawlstr identifica colecciones en el navegador, organiza fichas y documentos y extrae evidencias con su procedencia. Funding Agent compara las oportunidades con el perfil de una entidad, solicita información adicional cuando quedan requisitos por resolver y comprueba las citas que acompañan a cada respuesta.

En 96 consultas en castellano, inglés, catalán y euskera sobre 494 resúmenes, el método vectorial situó la referencia en primer lugar en 73 casos, frente a 39 con BM25. En una comparación equilibrada entre seis fuentes, las cifras fueron 43 y 19 aciertos en 72 búsquedas. Al proporcionar los pasajes de referencia, el extractor recuperó las 31 oraciones pertinentes y el filtrado conservó 24. La valoración de elegibilidad acertó en 24 de 48 casos. El sistema se abstuvo en diez de las doce preguntas sin respaldo. Una respuesta invirtió el sentido de un umbral a pesar de citar el texto correcto. La decisión de participar requiere comprobar las condiciones originales.

*Palabras clave* #text("-") Financiación pública, sistemas multiagente, recuperación de información.

#heading(numbering: none, outlined: false)[Abstract]
#set text(lang: "en", region: "gb")
A funding opportunity may appear in a results list, describe eligible applicants on a separate page and refer to an annex for exceptions. This thesis explores how to preserve the link between a requirement and its source when automating the search for research and innovation funding.

Two Python components implement the workflow. Crawlstr identifies collections in a browser, organises web pages and documents, and extracts statements with their provenance. Funding Agent compares opportunities against an applicant profile, requests further details to resolve outstanding conditions and checks the quotations supplied with each answer.

Across 96 queries in Spanish, English, Catalan and Basque over 494 summaries, vector retrieval ranked the target first in 73 cases, compared with 39 for BM25. In a separate comparison with equal representation from six sources, the two methods ranked the target first in 43 and 19 of 72 searches, respectively. Given the reference passages, the extractor retrieved all 31 relevant sentences and the filters retained 24. The eligibility assessor classified 24 of 48 cases correctly. The system abstained on ten of twelve questions with no supporting evidence. One answer reversed a threshold despite quoting the correct passage. Applicants still need to check the original terms before deciding whether to apply.

*Keywords* #text("-") Public funding, multi-agent systems, information retrieval.
