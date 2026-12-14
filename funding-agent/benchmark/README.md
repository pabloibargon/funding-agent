# Evaluación de Funding Agent

La propuesta contempla precisión, exhaustividad y F1 de extracción, ordenación de recomendaciones y fidelidad y pertinencia de respuestas RAG. La evaluación de Crawlstr cubre la extracción. Esta suite evalúa decisiones de elegibilidad, recomendaciones y preguntas y respuestas de Funding Agent. El corpus congelado contiene doce resúmenes de la base de datos de convocatorias de Wellcome y UKRI. La ejecución no requiere ni modifica la base de datos.

Desde `funding-agent/`, inicia los servicios Ollama configurados y ejecuta:

```sh
uv run python -m benchmark.run
uv run python -m benchmark.run --tasks eligibility matching
uv run python -m benchmark.run --tasks qa --output benchmark/qa-run
uv run python -m benchmark.report benchmark/qa-run/predictions.jsonl --reviews benchmark/qa-run/reviews.jsonl
```

`--config PATH` selecciona la configuración y `--output PATH` el directorio de salida. Se utilizan los modelos configurados de decisión, representación y generación. Las predicciones, el informe inicial y una plantilla de revisión se guardan en el directorio de salida. Al ejecutar de nuevo en el mismo directorio se sobrescriben estos archivos, incluidas las revisiones.

- **Elegibilidad:** 48 casos, cuatro por resumen. Un mismo requisito se contrasta con un perfil compatible, uno incompatible y otro incompleto. Un extracto administrativo sirve de control de no aplicabilidad. La exactitud y la precisión, exhaustividad y F1 por clase evalúan el componente de producción. Las condiciones son fragmentos seleccionados para esta evaluación y no coinciden necesariamente con los metadatos extraídos en la base de datos.
- **Recomendación:** 16 perfiles tienen un objetivo designado entre 12 candidatas. Las representaciones de los resúmenes proporcionan distancias coseno. La función de producción evalúa la `matching_condition` fijada en cada registro y ordena las candidatas. Se conserva la ordenación semántica original para la comparación emparejada, independientemente del orden de los casos de elegibilidad. Se calculan Recall@1, Recall@3, MRR y NDCG@3. La prueba mide este conjunto congelado de candidatas. La anotación de un solo objetivo no demuestra que los demás registros sean irrelevantes.
- **Preguntas y respuestas:** 24 preguntas con respuestas de referencia cubren 16 datos presentes y ocho preguntas que los resúmenes no pueden responder. El flujo de producción usa un almacén congelado que contiene únicamente el resumen seleccionado. Se evalúan la generación y la verificación, sin recuperación de fragmentos desde la base de datos activa ni cobertura de documentos completos. Revisa cada afirmación generada de forma independiente. Establece `faithful` en verdadero solo cuando la cita y el resumen la respalden, incluidas sus condiciones, y `relevant` en verdadero solo cuando responda a la pregunta. Consulta `data/corpus.jsonl` por identificador de registro para obtener contexto. No dejes valores nulos ni cambies los identificadores. Después ejecuta el comando de informe anterior. La fidelidad y la pertinencia son proporciones de afirmaciones valoradas por personas. No son puntuaciones Ragas ni miden la exhaustividad. Las abstenciones se presentan según exista respuesta en la referencia y no cuentan como respuestas fieles. El informe rechaza afirmaciones ausentes, adicionales, duplicadas o sin revisar.

Se trata de un conjunto reducido de regresión, seleccionado manualmente y redactado en inglés. Los perfiles, etiquetas y referencias adicionales se redactaron con ayuda de IA antes de ejecutar la suite ampliada y fueron revisados por el autor de la memoria. No se evalúan la vigencia ni la exhaustividad de las convocatorias. Consulta `../crawlstr/benchmark/README.md` para conocer la evaluación de extracción y recuperación y sus limitaciones.
