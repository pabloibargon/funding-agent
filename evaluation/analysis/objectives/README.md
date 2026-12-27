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

`live_discovery.py` abre el listado público en una sesión nueva de Chromium. Usa los agentes de consentimiento y descubrimiento de Crawlstr, con un máximo de cuatro pasos por agente y sin cargar recorridos guardados. La referencia se obtiene de los enlaces visibles después de resolver el consentimiento. El benchmark usa los listados de UKRI, BDNS y Research Ireland.

```sh
crawlstr/.venv/bin/python evaluation/analysis/objectives/live_discovery.py ukri
```

La orden emite un objeto JSON con las URL de referencia y las que devuelve el localizador recién compilado. El informe indica cuántas coinciden, cuántas quedan fuera de la referencia y si el orden coincide. Se admite `--base-url` para indicar otro servidor de inferencia.

## OE2 y OE4. Catálogo y preguntas

Se comprueban texto, ficha, dirección y posición de cada fragmento. Los anexos deben estar enlazados a una sección de la ficha y los PDF deben incluir un intervalo de páginas positivo y ordenado. Los 24 649 fragmentos tienen una ruta válida, 10 392 por sección y 14 257 por anexo.

Para cada una de las 387 condiciones se simula un único requisito pendiente y se llama a `followup_questions` con el cuestionario guardado. Se comprueba el vínculo de la primera pregunta y se repite la llamada tras marcarla como contestada. Se seleccionaron 381 preguntas vinculadas en 387 ensayos. Ninguna volvió a ofrecerse tras contestarla.

## OE3 y OE5. Evidencias y respuestas

Se calcula la redundancia como la proporción de apariciones adicionales de una oración anotada dentro del mismo caso en los bloques finales (0/28). La F1 de atributos se obtiene de las predicciones de esquema fijo del [panel de Crawlstr](../benchmarks/panel/crawlstr/REPORT.md).

Se contrastan las 47 citas con la URL y el texto del resumen mediante `source_quote`. Para cada pregunta con dato, un asistente de IA cotejó la respuesta con el valor de referencia y el contexto citado. En `answers.json` se identifica la primera afirmación que responde correctamente, numerada desde uno, y se incluye la justificación. El valor `null` indica que la respuesta omite o altera el dato. Se acertaron 10 de 12 preguntas y se registraron 10 abstenciones en las otras 12.
