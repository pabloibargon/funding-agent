# Evaluación de Crawlstr

¿Cómo distingue Crawlstr una convocatoria de una ayuda ya concedida? ¿Puede localizar la misma ficha si la consulta está en inglés o en castellano? El [informe de resultados](../../analysis/benchmarks/crawlstr/REPORT.md) recoge estas pruebas con textos de la BDNS, UKRI y Wellcome.

Los ejemplos incluyen convocatorias fáciles de confundir, como las de astronomía solar y extrasolar. Cada consulta tiene una ficha de referencia.

## Qué mide cada prueba

| Tarea | Muestra | Qué se compara |
| --- | --- | --- |
| `records` | 18 convocatorias y 18 ejemplos negativos | Si el sistema acepta las convocatorias individuales y descarta concesiones, organizaciones y textos administrativos. |
| `boundaries` | 24 fragmentos | Dónde empieza y termina cada oración. |
| `retrieval` | 12 resúmenes de la BDNS, 9 de UKRI y 3 de Wellcome | La posición de la ficha esperada para una consulta en inglés y otra en castellano por ficha. |
| `evidence` | 24 fragmentos, 8 sin requisitos | Qué requisitos se identifican al principio y cuáles se conservan tras el filtrado. |
| `fixed` | 9 resúmenes de la BDNS, 9 de UKRI y 3 de Wellcome | Las posiciones exactas de cinco campos definidos de antemano. |
| `discovered` | 3 resúmenes adicionales por fuente para descubrir los campos y los 21 anteriores para evaluarlos | Qué campos propone el modelo y dónde encuentra sus valores en textos que no ha visto durante el descubrimiento. |

El informe desglosa las métricas por fuente e idioma. Para la búsqueda, Recall@1 y Recall@3 indican con qué frecuencia la ficha aparece en primer lugar o entre las tres primeras. El rango recíproco medio (MRR) da más peso a los primeros puestos.

## Cómo se anotaron los textos

Un asistente de IA ayudó a preparar las anotaciones a partir del texto original. El autor revisó las etiquetas. Cada ejemplo conserva la dirección de la fuente y el identificador de registro. Las referencias proceden del texto y son independientes de las predicciones.

Los cinco campos son título, solicitantes, presupuesto total, plazo e intensidad de la ayuda. Solo cuentan los valores explícitos. Cada intervalo de `gold_spans` incluye el carácter inicial y excluye el final, lo que permite distinguir apariciones repetidas. Los alias de [tasks.py](tasks.py) relacionan los nombres en inglés y castellano.

Para los requisitos, `facts` agrupa las oraciones que expresan el mismo hecho. La numeración comienza en cero y los segmentos se unen con espacios antes de la extracción. Cada predicción puede coincidir con una sola referencia, de modo que tanto los duplicados como las omisiones afectan a la puntuación.

## Repetir las pruebas

Los textos están en [data](data/), por lo que se pueden ejecutar las pruebas sin PostgreSQL. El entorno se prepara con `uv sync` desde `crawlstr/`. Se necesita Ollama con soporte para SystemOne y los modelos `d1:2b`, `embeddinggemma` y `lfm3`. Para los metadatos también hace falta `fastino/gliner2.5-multi-v1` en la caché de Hugging Face.

El primer comando ejecuta todas las pruebas. Los otros dos son ejemplos para seleccionar tareas concretas.

```sh
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --tasks records evidence
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --tasks fixed boundaries
```

El informe y las predicciones se guardan en `../evaluation/crawlstr/benchmark/latest/`. Se puede elegir otra carpeta con `--output RUTA` y otro servidor con `--ollama URL`.

Para recalcular las métricas a partir de las predicciones guardadas, se ejecuta el siguiente comando desde el mismo directorio de Crawlstr.

```sh
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.report ../evaluation/crawlstr/benchmark/latest/predictions.jsonl
```

La [comparación con BM25](../../analysis/lexical.py) mantiene juntas las dos consultas de cada ficha y los resultados de ambos métodos. El remuestreo se realiza dentro de cada fuente y conserva las mismas candidatas.
