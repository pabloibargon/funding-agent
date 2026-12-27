# Evaluación de Funding Agent

El [informe de resultados](../../analysis/benchmarks/funding-agent/REPORT.md) estudia cómo Funding Agent interpreta un requisito, ordena las convocatorias y responde cuando falta información. Las tres pruebas utilizan [doce resúmenes](data/corpus.jsonl) de Wellcome y UKRI, seleccionados a mano y escritos en inglés.

## Elegibilidad

Cada resumen da lugar a cuatro casos. El mismo requisito se contrasta con un perfil que lo cumple, otro que lo incumple y un tercero que aporta información insuficiente. El cuarto caso comprueba si el sistema reconoce que un texto administrativo carece de requisitos.

El informe recoge la exactitud global de las 48 decisiones y la precisión, exhaustividad y F1 de cada clase.

## Recomendaciones

Para cada uno de los 16 perfiles se eligió una convocatoria de referencia entre doce candidatas. La primera ordenación usa la distancia coseno entre vectores. La segunda incorpora la evaluación del requisito indicado en `matching_condition` para cada ficha.

Recall@1 y Recall@3 muestran con qué frecuencia aparece la referencia en primer lugar o entre las tres primeras. MRR y NDCG@3 reflejan su posición en la lista.

## Preguntas y respuestas

El chat recibe únicamente el resumen seleccionado. De las 24 preguntas, 16 se pueden contestar con ese texto y ocho requieren información adicional. Así se estudia cuándo el chat responde y cuándo se abstiene.

El autor revisó los perfiles, las etiquetas y las respuestas de referencia, en cuya preparación colaboró un asistente de IA.

## Repetir las pruebas

Con Ollama en ejecución, se pueden lanzar las tres pruebas desde `funding-agent/` sin conexión a PostgreSQL. El primer comando ejecuta todas las tareas. Los otros dos permiten evaluar por separado las recomendaciones y el chat.

```sh
PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run
PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run --tasks eligibility matching
PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run --tasks qa --output ../evaluation/funding-agent/benchmark/qa-run
```

La opción `--config RUTA` selecciona la configuración de los modelos. La carpeta de salida contiene las predicciones, el informe y una plantilla de revisión. **Al repetir una ejecución en la misma carpeta se sobrescriben también las revisiones.** Se puede elegir otra con `--output RUTA`.

## Valorar las respuestas del chat

La plantilla `reviews.jsonl` permite valorar cada afirmación por separado con ayuda del [resumen original](data/corpus.jsonl). Cada afirmación tiene dos campos.

| Campo | Cuándo vale `true` |
| --- | --- |
| `faithful` | La cita y el resumen respaldan la afirmación con todas sus condiciones. |
| `relevant` | La afirmación responde a la pregunta. |

En los demás casos el valor es `false`. El informe necesita una valoración completa por identificador. Para calcularlo tras revisar las respuestas del ejemplo anterior, se ejecuta el siguiente comando desde `funding-agent/`.

```sh
PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.report ../evaluation/funding-agent/benchmark/qa-run/predictions.jsonl --reviews ../evaluation/funding-agent/benchmark/qa-run/reviews.jsonl
```

La fidelidad y la pertinencia indican la proporción de afirmaciones que cumplen cada criterio según la revisión humana. Las abstenciones se cuentan aparte según hubiera información suficiente para responder.
