# Comparación de seis portales de financiación

El panel compara convocatorias de la BDNS en castellano, UKRI, Wellcome y Funding & Tenders en inglés, ACCIÓ en catalán y SPRI en euskera. Cada portal aporta el mismo número de ejemplos por tarea.

La prueba de búsqueda utiliza las mismas 72 consultas en dos catálogos, uno de 18 fichas y otro de 494.

[Resultados por fuente e idioma](REPORT.md) · [Extracción y búsqueda](crawlstr/REPORT.md) · [Elegibilidad, recomendaciones y chat](funding-agent/REPORT.md)

## Qué aporta cada portal

| Tarea | Casos por fuente | Diseño |
|---|---:|---|
| Clasificación individual de registros | 6 | Tres oportunidades y tres exclusiones |
| Descubrimiento del esquema | 3 | Resúmenes de desarrollo distintos de los utilizados para evaluar atributos |
| Extracción de atributos | 3 | Posiciones de caracteres para etiquetas fijas y descubiertas |
| Límites de oración y evidencias | 4 | Tres fragmentos con requisitos y un control negativo |
| Recuperación | 12 | Tres resúmenes objetivo con una consulta en cada uno de los cuatro idiomas |
| Elegibilidad | 8 | Dos registros con las cuatro etiquetas de condición para cada uno |
| Ordenación | 2 | Una referencia por perfil entre las doce candidatas |
| Preguntas | 4 | Un dato disponible y otro ausente para cada registro |

Un asistente de IA preparó los casos a partir de los textos de los portales antes de evaluar cada módulo. El panel comparte algunos ejemplos y traducciones con las pruebas de cada módulo.

## Cómo leer las métricas

**Clasificación y extracción.** Una convocatoria individual cuenta como acierto aunque ya haya cerrado. Entre los ejemplos negativos hay concesiones directas, noticias y trámites. Para los atributos importa la posición exacta del texto. Por ejemplo, si una tarjeta europea repite el plazo, las dos apariciones cuentan. Un límite por solicitante queda fuera del presupuesto total. Las instrucciones de extracción están en inglés y la puntuación admite nombres de campos en las lenguas de cada portal.

**Requisitos.** Varias oraciones pueden expresar el mismo hecho. El informe distingue entre recuperar el pasaje exacto y conservar la oración pertinente dentro de un bloque más largo. La segunda medida ayuda a entender qué información sigue disponible después del filtrado.

**Búsqueda y recomendación.** Las 72 consultas corresponden a 18 fichas con cuatro consultas cada una. Los empates se resuelven por identificador ascendente. Para recomendar convocatorias, el panel compara la ordenación semántica con otra que da un peso de 0,25 a la elegibilidad. Cada caso de elegibilidad proporciona un requisito o, como control, un texto sin requisitos.

**Preguntas y respuestas.** El chat recibe el resumen y, en algunos casos, un pasaje adicional. La prueba distingue entre preguntas con respuesta en el texto y preguntas que requieren más información.

## Consultar o repetir el análisis

Desde la raíz, `python3 evaluation/analysis/benchmarks/panel/report.py` genera el resumen a partir de las predicciones guardadas, sin consultar servicios externos.

Para volver a ejecutar los modelos, el [anexo de la memoria](../../../../docs/chapters/11-anexo.typ) detalla las versiones utilizadas. Estos comandos comprueban los datos y guardan las nuevas predicciones en un directorio temporal.

```sh
panel="$PWD/evaluation/analysis/benchmarks/panel"
python3 "$panel/report.py" --check
out=$(mktemp -d)
(cd crawlstr && HF_HUB_OFFLINE=1 OMP_NUM_THREADS=3 PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run \
    --data "$panel/crawlstr/data" --output "$out/crawlstr")
(cd funding-agent && PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run \
    --data "$panel/funding-agent/data" --output "$out/funding-agent")
```

Solo la búsqueda sobre las 494 fichas necesita PostgreSQL. El siguiente comando comprueba que la base coincide con el catálogo de evaluación y sobrescribe `catalogue.jsonl` si la comprobación tiene éxito.

```sh
(cd crawlstr && uv run python "$panel/catalogue.py")
```
