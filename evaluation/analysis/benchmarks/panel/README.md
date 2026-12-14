# Evaluación de seis fuentes

[Resultados por fuente](REPORT.md) | [Métricas de Crawlstr](crawlstr/REPORT.md) | [Métricas de Funding Agent](funding-agent/REPORT.md)

El panel cubre la BDNS, UKRI, Wellcome, el portal europeo Funding & Tenders, ACCIÓ y SPRI. Las lenguas de publicación son, respectivamente, castellano, inglés, inglés, inglés, catalán y euskera. Cada fuente aporta los siguientes casos.

| Tarea | Casos por fuente | Diseño |
|---|---:|---|
| Clasificación individual de registros | 6 | Tres oportunidades y tres exclusiones |
| Descubrimiento del esquema | 3 | Resúmenes de desarrollo distintos de los utilizados para evaluar atributos |
| Extracción de atributos | 3 | Posiciones de caracteres para etiquetas fijas y descubiertas |
| Límites de oración y evidencias | 4 | Tres fragmentos con requisitos y un control negativo |
| Recuperación | 12 | Tres resúmenes objetivo con una consulta en cada lengua, ca, eu, es y en |
| Elegibilidad | 8 | Dos registros con las cuatro etiquetas de condición para cada uno |
| Ordenación | 2 | Una referencia por perfil entre las doce candidatas |
| Preguntas | 4 | Un dato disponible y otro ausente para cada registro |

El autor revisó la evaluación anterior. El asistente preparó esta ampliación a partir del texto capturado de los portales antes de evaluar cada módulo. Algunos casos y traducciones reutilizan material anterior. Los recuentos se presentan por separado y no deben añadirse al experimento anterior como observaciones independientes.

- La clase positiva identifica una convocatoria individual independientemente de su fecha de cierre. Los controles incluyen concesiones directas, noticias e información sobre trámites.
- Los datos de extracción usan posiciones literales de caracteres Unicode. Los títulos y plazos repetidos en las tarjetas europeas se anotan en las dos posiciones visibles. Un máximo por solicitante no cuenta como presupuesto total. Los alias localizados solo afectan a la evaluación del campo. La instrucción de extracción permanece en inglés para todas las fuentes.
- Los identificadores de evidencia indican el registro y el fragmento. Los hechos agrupan índices de oraciones equivalentes. Se informa por separado de la coincidencia exacta y de la cobertura de oraciones. Un bloque puede contener la oración pertinente sin obtener una coincidencia exacta.
- La recuperación compara 18 objetivos en un conjunto cerrado y después reutiliza las 72 consultas frente a los 494 resúmenes. El script del catálogo completo comprueba las huellas de la instantánea anterior y recalcula los vectores en memoria. Los empates se resuelven por identificador ascendente.
- El corpus de la aplicación incluye el resumen y, cuando es necesario, un extracto del fragmento indicado. La elegibilidad evalúa un requisito facilitado. La cuarta clase comprueba un texto que no es un requisito. La recomendación compara la ordenación semántica con una ponderación de elegibilidad de 0,25. En preguntas y respuestas, la ausencia significa que el dato no aparece en el extracto facilitado. Una salida con afirmaciones no demuestra por sí sola la corrección de la respuesta. La plantilla de revisión está sin puntuar.
- Las trazas históricas de estrategias europeas y la auditoría regional de pasajes son experimentos separados. El panel no mide la navegación en directo por los portales.

## Reproducción

Desde la raíz del repositorio, valida los datos antes de la inferencia. Los siguientes comandos escriben en un directorio temporal para conservar los archivos publicados.

```sh
panel="$PWD/evaluation/analysis/benchmarks/panel"
python3 "$panel/report.py" --check
out=$(mktemp -d)
(cd crawlstr && HF_HUB_OFFLINE=1 OMP_NUM_THREADS=3 PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run \
    --data "$panel/crawlstr/data" --output "$out/crawlstr")
(cd funding-agent && PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run \
    --data "$panel/funding-agent/data" --output "$out/funding-agent")
```

Utiliza los modelos locales y las versiones indicadas en el anexo de la memoria. Solo la ejecución con el catálogo completo necesita PostgreSQL. Sobrescribe `catalogue.jsonl` si la base de datos coincide con la instantánea original.

```sh
(cd crawlstr && uv run python "$panel/catalogue.py")
```

Para validar y reproducir el resumen archivado sin servicios ni llamadas a modelos, ejecuta `python3 evaluation/analysis/benchmarks/panel/report.py`. Los informes individuales de cada módulo incluyen precisión y F1 junto a los recuentos de exhaustividad.
