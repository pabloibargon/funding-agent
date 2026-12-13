#heading(numbering: none)[Anexo A. Reproducción de los análisis]

#heading(level: 2, numbering: none)[Materiales de referencia]

La memoria utiliza tres directorios hermanos. `crawlstr` contiene la biblioteca de navegación y extracción, las pruebas, el banco bilingüe y los experimentos documentales. `funding-agent` contiene la aplicación. En `docs/analysis` se incluyen los cálculos de solapamiento, las pruebas adicionales y el piloto. Las rutas que siguen parten de la raíz que contiene esos tres directorios.

#figure(table(
  columns: (1.13fr, 1fr),
  table.header([Material], [Localización]),
  [Ejemplos bilingües], [`crawlstr/benchmark/data/`],
  [Resultados por caso], [`crawlstr/benchmark/results/`],
  [Recorridos del navegador], [`crawlstr/workflows/`],
  [Diseños y trazas documentales], [`crawlstr/experiments/` y `crawlstr/traces/`],
  [Comparación literal], [`docs/analysis/traces.py`],
  [Pruebas de la aplicación], [`docs/analysis/test_funding.py`],
  [Piloto y predicciones], [`docs/analysis/pilot.py` y `docs/analysis/pilot.jsonl`],
), caption: [Archivos necesarios para revisar las comparaciones de la memoria.])

La línea de base del 11 de diciembre de 2026 identifica D1 2B Q8_0, EmbeddingGemma 300M BF16 y LFM3 1.7B `Q4_K_M` mediante los prefijos de huella `073313d92b53`, `0800cbac9c20` y `3793e1e6e226`. El modelo de entidades corresponde al punto de control `fastino/gliner2.5-multi-v1`, revisión `7b005274e82d`. El informe técnico del banco detalla el transporte local empleado.

#heading(level: 2, numbering: none)[Recalcular resultados guardados]

Los dos primeros comandos calculan los índices de Jaccard, los recuentos de decisiones y la referencia BM25 con la biblioteca estándar de Python. El tercero reconstruye las tablas desde las predicciones. Se requiere Python 3.11 o posterior y el entorno de dependencias del proyecto para importar sus módulos.

```sh
python3 docs/analysis/traces.py
python3 docs/analysis/lexical.py
(cd crawlstr && uv run python -m benchmark.report \
    benchmark/results/predictions.jsonl)
```

La comparación de entradas y salidas utiliza la traza de validación ampliada del 12 de diciembre de 2026, iniciada a las 12:12:47 UTC. Se toman los eventos `candidate` por pertenencia a cada estrategia y los eventos `production_final` en modo `compression`. Las decisiones proceden de `arm_summary`. Las trazas de los ensayos complementarios se distinguen por los nombres `source_specificity`, `validate_same_chunk` y `final_quality`.

#heading(level: 2, numbering: none)[Pruebas y nueva inferencia]

Las pruebas de navegador requieren Chromium y, para las dos de agentes, un servicio de decisión compatible con la configuración de Crawlstr. Las de Funding Agent utilizan dobles de prueba. El último comando ejecuta las 24 entradas del piloto con los servicios locales y dirige las predicciones a un archivo separado para preservar la ejecución analizada.

```sh
(cd crawlstr && uv run playwright install chromium)
(cd crawlstr && uv run python -m pytest -q -rs)
(cd funding-agent && uv run python ../docs/analysis/test_funding.py)
(cd funding-agent && uv run python ../docs/analysis/pilot.py) \
    > docs/analysis/pilot-nuevo.jsonl
```

En el piloto, `expected` representa el estado o dato de referencia. Para elegibilidad se compara con `actual` y se inspecciona la distribución de puntuaciones. Para consulta se contrasta la lista de afirmaciones de `generated` con `verified`. El valor nulo de referencia indica que la pregunta requiere información ausente en el pasaje.

#heading(level: 2, numbering: none)[Ejecución del prototipo]

El flujo completo requiere una base PostgreSQL con pgvector, los modelos configurados y los servicios que atienden las peticiones de decisión, generación y representación. La variable de entorno `CRAWLSTR_POSTGRES_DSN` permite seleccionar la misma base en ambos proyectos. Se configura la URL de origen en Crawlstr y se comprueba que la propiedad de extracción coincide con el campo de elegibilidad de Funding Agent.

```sh
(cd crawlstr && uv run python -m crawlstr)
(cd funding-agent && uv run python -m funding questionnaire)
(cd funding-agent && uv run python -m funding app)
```

La primera operación escribe registros y metadatos. La segunda sustituye el cuestionario persistido. Tras regenerarlo se inicia una sesión nueva de la aplicación para utilizar los identificadores actualizados. La memoria puede compilarse de forma independiente desde la raíz con `typst compile docs/main.typ docs/main.pdf`.
