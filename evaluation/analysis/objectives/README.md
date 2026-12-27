# Comprobación de los objetivos específicos

Los comandos se ejecutan desde la raíz con los entornos de ambos proyectos instalados mediante `uv sync` y el submódulo Crawlstr inicializado.

## Resultados guardados

```sh
python3 evaluation/analysis/benchmarks/panel/report.py
funding-agent/.venv/bin/python evaluation/analysis/objectives/report.py
cat database/grants.dump.0? | docker run --rm -i --network none pgvector/pgvector:pg17 pg_restore --data-only -f - | funding-agent/.venv/bin/python evaluation/analysis/objectives/catalogue.py
```

El primer informe reproduce la comparación entre fuentes. El segundo lee las salidas de navegación y del panel. El tercero procesa los bloques COPY de la copia de PostgreSQL 17 por la entrada estándar. También se puede usar `pg_restore --data-only -f -` de PostgreSQL 17 en lugar del contenedor.

## OE1. Navegación

En `listings/` se conservan las secciones de los listados del 27 de diciembre de 2026. Se extrajo el HTML de las secciones de resultados y se retiraron scripts, estilos, imágenes y controles de formulario. Los JSON incluyen la dirección de origen, los selectores de ejecuciones anteriores y las URL de referencia en orden de aparición. Las referencias se obtuvieron de los enlaces de las tarjetas antes de ejecutar el modelo.

- [UKRI](https://www.ukri.org/opportunity/) aporta las primeras tres páginas de diez tarjetas, ordenadas por fecha de publicación. Se usaron los enlaces de título con atributo `rel="bookmark"`. El enlace de avance se redirigió a la siguiente copia local.
- [Wellcome](https://wellcome.org/research-funding/schemes) aporta seis programas de la primera sección. Las tres tarjetas de «Other funding opportunities» se mantienen como distractores.
- [SPRI](https://www.spri.eus/es/financiacion-empresas/) aporta diez enlaces de ayudas repartidos en dos grupos de ocho y dos tarjetas. Esta captura en castellano se usa para navegación. El panel multilingüe usa fichas en euskera.

Para repetir la prueba con Chromium se instala el navegador con `(cd crawlstr && uv run playwright install chromium)`. La segunda orden también ejecuta el descubrimiento y requiere el modelo local `crawlstr-d1:16k` (51ae585bdfe4) en Ollama. Se admite `--base-url` para indicar otro servidor.

```sh
crawlstr/.venv/bin/python evaluation/analysis/objectives/navigation.py
crawlstr/.venv/bin/python evaluation/analysis/objectives/navigation.py --discover
```

La semilla de muestreo es 42. En cada primera página se ejecuta la selección del grupo y la compilación del localizador. Se cuentan las URL obtenidas con ese localizador. De manera independiente se aplican los selectores guardados con `Workflow.prepare` y `iter_pages`. Solo UKRI tiene una acción de avance. Se cuentan los aciertos por intersección de URL en cada página. En `navigation.jsonl` se conservan los resultados por portal.

La prueba de control añade una clase al cuerpo del documento. A continuación se modifica el encabezado de UKRI, el título de la primera tarjeta de Wellcome o la clase del segundo grupo de SPRI. Se registra si se produce `WorkflowError` al preparar la colección. Se comprobaron tres detecciones y tres controles estables.

## OE2 y OE4. Catálogo y preguntas

Se comprueban texto, ficha, dirección y posición de cada fragmento. Los anexos deben estar enlazados a una sección de la ficha y los PDF deben incluir un intervalo de páginas positivo y ordenado. Los 24 649 fragmentos tienen una ruta válida, 10 392 por sección y 14 257 por anexo.

Para cada una de las 387 condiciones se simula un único requisito pendiente y se llama a `followup_questions` con el cuestionario guardado. Se comprueba el vínculo de la primera pregunta y se repite la llamada tras marcarla como contestada. Se seleccionaron 381 preguntas vinculadas en 387 ensayos. Ninguna volvió a ofrecerse tras contestarla.

## OE3 y OE5. Evidencias y respuestas

Se calcula la redundancia como la proporción de apariciones adicionales de una oración anotada dentro del mismo caso en los bloques finales (0/28). La F1 de atributos se obtiene de las predicciones de esquema fijo del [panel de Crawlstr](../benchmarks/panel/crawlstr/REPORT.md).

Se contrastan las 47 citas con la URL y el texto del resumen mediante `source_quote`. Para cada pregunta con dato, un asistente de IA cotejó la respuesta con el valor de referencia y el contexto citado. En `answers.json` se identifica la primera afirmación que responde correctamente, numerada desde uno, y se incluye la justificación. El valor `null` indica que la respuesta omite o altera el dato. Se acertaron 10 de 12 preguntas y se registraron 10 abstenciones en las otras 12.
