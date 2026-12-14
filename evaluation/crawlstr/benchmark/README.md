# Evaluación de Crawlstr

La evaluación ampliada utiliza fragmentos congelados de la base de datos de convocatorias con las direcciones de las fuentes y los identificadores de registro. Las adiciones son anotaciones preparadas con ayuda de IA a partir del texto de origen, sin utilizar los campos extraídos ni las predicciones como etiquetas. El autor de la memoria revisó las etiquetas. Ejecuta `python3 evaluation/analysis/check_benchmarks.py` desde el repositorio principal para comprobar las referencias, la coherencia de los intervalos y la separación de los conjuntos.

## Ejecución

Desde `crawlstr/`, ejecuta `uv sync`, inicia Ollama con soporte SystemOne y asegúrate de que están disponibles `d1:2b`, `embeddinggemma` y `lfm3`. Las tareas de metadatos también necesitan el punto de control `fastino/gliner2.5-multi-v1` en la caché de Hugging Face.

```sh
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --tasks records evidence
PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --tasks fixed boundaries
```

Los resultados se escriben en `../evaluation/crawlstr/benchmark/latest/REPORT.md` y `predictions.jsonl`. Utiliza `--output PATH` para cambiar el directorio de salida y `--ollama URL` para seleccionar otro servidor Ollama. Recalcula las puntuaciones de predicciones guardadas con `PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.report ../evaluation/crawlstr/benchmark/latest/predictions.jsonl`. Los conjuntos congelados no necesitan acceso a la base de datos.

## Tareas y anotaciones

| Tarea | Conjunto de datos | Anotación y puntuación |
|---|---|---|
| `records` | 36 resúmenes y fragmentos, 18 positivos y 18 negativos que incluyen bloques administrativos de fechas | Aceptar oportunidades individuales y rechazar concesiones, organizaciones y otros contenidos que no son oportunidades. Se informa de la exactitud y de la precisión, exhaustividad y F1 de la clase positiva. |
| `boundaries` | 24 fragmentos de evidencias | Comparar los límites de oración con los segmentos anotados. |
| `retrieval` | 24 resúmenes reales, 12 de BDNS, 9 de UKRI y 3 de Wellcome, cada uno con una consulta en inglés y otra en castellano | Cada consulta tiene un registro objetivo. Se informa de recall@1, recall@3 y rango recíproco medio. |
| `evidence` | 24 fragmentos, incluidos 8 negativos | Extraer evidencias de elegibilidad. La referencia enumera los índices de oración agrupados por hecho equivalente. Se puntúan los enunciados iniciales, los hechos y las evidencias finales. |
| `fixed` | 21 resúmenes, 9 de BDNS, 9 de UKRI y 3 de Wellcome | Extraer cinco campos fijos y puntuar los intervalos exactos de caracteres Unicode. Los campos ausentes se anotan como vacíos. |
| `discovered` | 9 resúmenes de desarrollo separados, 3 por fuente, y los mismos 21 resúmenes reservados para prueba | Descubrir un esquema por fuente y puntuar sus campos y los intervalos del conjunto de prueba. Los identificadores de desarrollo y prueba no se solapan. |

Las anotaciones de metadatos utilizan intervalos semiabiertos `gold_spans` sobre el resumen original, que permiten distinguir valores repetidos. Los títulos, solicitantes, presupuestos totales, plazos e intensidades de ayuda se anotan solo cuando aparecen explícitamente. Los alias de campos de `tasks.py` relacionan etiquetas inglesas y españolas para la puntuación. Los fragmentos conservan el texto capturado e identifican el registro original y el fragmento o segmento del resumen mediante el identificador de caso. Para la inferencia, los segmentos se unen con espacios. `facts` utiliza índices de segmento que comienzan en cero y agrupa las alternativas equivalentes. La correspondencia uno a uno penaliza tanto las salidas adicionales como las omitidas.

El informe presenta resultados agregados, por fuente y por lengua. En esta muestra, la fuente y el idioma varían conjuntamente. Su tamaño, la selección manual de fragmentos y la anotación de un único objetivo por consulta permiten usarla para pruebas de regresión, pero no para estimar resultados sobre toda la población. No mide la navegación en directo, la exhaustividad de evidencias en documentos completos ni las decisiones de elegibilidad. Se eliminaron resultados sintéticos archivados porque no evalúan este conjunto.

La ampliación incluye alternativas próximas, como astronomía solar y extrasolar o dos líneas de eficiencia energética de IA. Para comparaciones emparejadas con BM25, pasa las predicciones guardadas a `evaluation/analysis/lexical.py` en el repositorio principal. El remuestreo estratificado selecciona registros dentro de cada fuente, manteniendo emparejadas las dos lenguas y ambos métodos, y conserva fijo el conjunto de candidatas.
