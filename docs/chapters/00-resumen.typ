#heading(numbering: none, outlined: false)[Resumen]

Una convocatoria puede anunciarse en una tarjeta de resultados, precisar los destinatarios en una ficha y remitir a un anexo para las excepciones. En ese recorrido resulta fácil perder la relación entre una condición y el texto que la justifica. Este trabajo estudia cómo conservarla al automatizar la búsqueda de financiación pública para proyectos de investigación e innovación.

Se han desarrollado dos componentes en Python. Crawlstr identifica colecciones en el navegador, organiza fichas y documentos y extrae evidencias con su procedencia. Funding Agent compara las oportunidades con el perfil de una entidad, solicita información adicional cuando quedan requisitos por resolver y comprueba las citas que acompañan a cada respuesta.

La evaluación combina casos bilingües de contenido ficticio, trazas de tres registros con documentación europea y pruebas de la aplicación. En 24 casos de extracción, la agrupación y el filtrado elevan la medida F1 por hecho del 66,7 % al 75,4 %. Los criterios de elegibilidad alcanzan el 85,7 %, frente al 44,4 % de las intensidades de ayuda. En los documentos europeos, seguir los enlaces de las secciones cambia qué textos se recuperan y permite estudiar cuánto material comparten las convocatorias. En el piloto de consulta, el sistema respondió a tres de las cuatro preguntas con evidencia y se abstuvo en las cuatro sin respaldo.

*Palabras clave* · Financiación pública, sistemas multiagente, extracción de información, recomendación, generación aumentada por recuperación.

#heading(numbering: none, outlined: false)[Abstract]
#set text(lang: "en", region: "gb")
A funding opportunity may appear in a results list, describe eligible applicants on a separate page and refer to an annex for exceptions. This thesis explores how to preserve the link between a requirement and its source when automating the search for research and innovation funding.

Two Python components implement the workflow. Crawlstr identifies collections in a browser, organises web pages and documents, and extracts statements with their provenance. Funding Agent compares opportunities against an applicant profile, requests further details to resolve outstanding conditions and checks the quotations supplied with each answer.

The evaluation combines fictional bilingual examples, processing traces from three records linked to European funding documents and application tests. Across 24 extraction cases, grouping and filtering raise fact-level F1 from 66.7% to 75.4%. Eligibility criteria reach 85.7%, while funding rates reach 44.4%. In the European records, following links from selected sections changes which passages are retrieved and reveals how much text different opportunities share. In a question-answering pilot, the system answered three of four questions with supporting evidence and abstained on all four unsupported questions.

*Keywords* · Public funding, multi-agent systems, information extraction, recommendation, retrieval-augmented generation.
