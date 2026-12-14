# Ejecución congelada de la evaluación, 14 de diciembre de 2026

Los dos informes y archivos de predicciones utilizan las anotaciones ampliadas. El conjunto de datos de Crawlstr también se archiva aquí porque la biblioteca reside en un submódulo Git independiente. Utiliza los archivos JSONL archivados en `crawlstr/benchmark/data/` si la versión del submódulo es anterior a la ampliación. Los casos de Funding Agent se encuentran en `funding-agent/benchmark/data/` del repositorio principal. Desde la raíz de la memoria, comprueba los datos con `sha256sum -c docs/analysis/benchmarks/inputs.sha256`.

Los datos se fijaron antes de la evaluación. Las consultas, etiquetas y perfiles añadidos fueron redactados por un asistente de IA a partir del material de origen congelado. El autor revisó las anotaciones del banco original. Son casos de regresión, no muestras independientes de todas las convocatorias. Para repetir la evaluación no se necesitan páginas activas ni datos de solicitantes.

Crawlstr se ejecutó en dos grupos, primero boundaries, records, retrieval y evidence y después fixed y discovered. Funding Agent ejecutó eligibility, matching y QA por separado. Las predicciones de cada suite se concatenaron en ese orden y se evaluaron con su propio módulo benchmark.report. El archivo de revisión de QA es una plantilla sin rellenar.

El remuestreo emparejado de BM25 y el diagnóstico exploratorio de oraciones completas pueden reproducirse con los comandos del anexo de la memoria. El segundo se añadió después de examinar la ampliación de bloques y complementa las puntuaciones estrictas.

El [informe regional](regional/REPORT.md) utiliza el catálogo de 494 registros. Consulta los [métodos regionales](../regional/README.md) para reproducirlo. Cada fila de idioma evalúa los mismos seis objetivos de la fuente regional indicada. Las lenguas de consulta y registro utilizan códigos ISO, ca para catalán, eu para euskera, es para castellano y en para inglés.

El [panel de seis fuentes](panel/README.md) es una comparación equilibrada independiente que utiliza los seis portales y cuatro lenguas de consulta. Sus datos y predicciones se conservan por separado de los informes históricos anteriores.
