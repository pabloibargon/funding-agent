# Experimentos de Crawlstr y Funding Agent

Cada experimento incluye un informe con las métricas por tarea y un archivo JSONL con las predicciones de cada caso.

| Proyecto | Informe | Predicciones |
| --- | --- | --- |
| Crawlstr | [Informe](crawlstr/REPORT.md) | [JSONL](crawlstr/predictions.jsonl) |
| Funding Agent | [Informe](funding-agent/REPORT.md) | [JSONL](funding-agent/predictions.jsonl) |

## Datos y método

Los ejemplos proceden de textos guardados antes del experimento. El autor participó en la revisión de las anotaciones y un asistente de IA ayudó a redactar consultas, etiquetas y perfiles.

[Crawlstr](../../crawlstr/benchmark/) evaluó primero `boundaries`, `records`, `retrieval` y `evidence`, y después `fixed` y `discovered`. [Funding Agent](../../funding-agent/benchmark/) evaluó por separado `eligibility`, `matching` y `qa`. Para cada informe se reunieron las predicciones en ese orden y se calcularon las métricas con el módulo `benchmark.report` correspondiente.

La carpeta [data](crawlstr/data/) conserva los ejemplos de Crawlstr usados en esta ejecución. Los [casos de Funding Agent](../../funding-agent/benchmark/data/) están junto al código de evaluación. Se pueden comprobar los archivos desde la raíz con `sha256sum -c evaluation/analysis/benchmarks/inputs.sha256`.

El [anexo de la memoria](../../../docs/chapters/11-anexo.typ) explica la comparación emparejada con BM25 y el análisis de oraciones completas. Este análisis permite identificar los fragmentos que incluyen la oración correcta junto con texto adicional.

## Otros experimentos

El [estudio regional](../regional/) amplía la búsqueda a 494 fichas. El [panel de seis fuentes](panel/) compara los portales con el mismo número de casos por tarea. Cada estudio tiene sus propias predicciones y su propio informe.
