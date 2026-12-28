# Funding Agent

Con Funding Agent se puede buscar financiación para un proyecto. A partir de la descripción del proyecto y de las respuestas a un cuestionario, se ordenan las convocatorias y se indica qué requisitos parecen cumplirse y cuáles quedan por comprobar. También se pueden hacer preguntas sobre una convocatoria concreta y leer los pasajes en los que se basa la respuesta.

El [catálogo de ejemplo](database/) reúne 494 convocatorias de seis portales que [Crawlstr](crawlstr/) recopiló en diciembre de 2026.

## Primera búsqueda con Docker

Se necesitan Git, Docker y el complemento Compose. La primera vez, Ollama descarga los modelos EmbeddingGemma, LFM3 y D1 (unos 3,7 GB en total). La descarga puede tardar varios minutos.

```sh
git clone --recurse-submodules https://github.com/pabloibargon/funding-agent.git
cd funding-agent
docker compose up --build
```

Si el repositorio ya está clonado, se ejecuta `git submodule update --init --recursive` en la raíz y después `docker compose up --build`. Se puede seguir el arranque desde otra terminal con `docker compose logs -f app db-init`.

Cuando Streamlit esté listo, se abre [localhost:8501](http://localhost:8501). Se describe el proyecto, se responden las preguntas para las que se dispone de información y se pulsa **Find funding opportunities**.

## Cómo leer las recomendaciones

La aplicación descarta las convocatorias en las que detecta una incompatibilidad. Para las demás, muestra una valoración provisional según el perfil del solicitante y los requisitos que ha podido extraer.

| Estado | Qué significa |
| --- | --- |
| **Apparently eligible** | La aplicación ha podido evaluar los requisitos aplicables y no ha detectado incumplimientos. |
| **Preliminarily eligible** | Quedan condiciones por comprobar. Algunas se pueden aclarar con preguntas adicionales. |
| **Uncertain** | Faltan datos sobre los requisitos o ninguna de las condiciones extraídas se aplica al caso. |

Al abrir una convocatoria, se puede preguntar, por ejemplo, qué gastos cubre la ayuda. El chat consulta el resumen, la ficha y los documentos vinculados en exclusiva a esa convocatoria.

El chat usa los tres últimos turnos para interpretar preguntas de seguimiento. Las citas proceden de las fuentes y reproducen el texto original.

## Configuración de Docker

Solo la interfaz está disponible en el equipo local. PostgreSQL y Ollama se comunican con la aplicación por la red interna de Docker. Al detener los servicios con `docker compose down`, los volúmenes conservan el catálogo y los modelos. Para volver a arrancar, basta con `docker compose up -d`.

Estas opciones se pueden ajustar en un archivo `.env` en la raíz del repositorio.

| Variable | Valor inicial | Efecto |
| --- | --- | --- |
| `LOAD_SAMPLE` | `1` | Restaura la copia al inicializar un volumen nuevo. Con `0` crea las tablas vacías. Se respeta cualquier catálogo ya inicializado. |
| `APP_PORT` | `8501` | Puerto local de Streamlit. |
| `FUNDING_TOP_K` | `10` | Convocatorias que se evalúan por búsqueda. Con Python, la configuración local usa 100, lo que puede tardar más en CPU. |
| `POSTGRES_PASSWORD` | `funding` | Contraseña interna de PostgreSQL. Se elige antes de crear el volumen y se conserva en los siguientes arranques. |

## Creación de un catálogo propio

El catálogo de ejemplo ya incluye 129 preguntas. Para recopilar otras convocatorias, se puede crear un proyecto de Compose independiente en el puerto 8502. Así se conservan los datos de ejemplo.

Por defecto, Crawlstr recorre el portal europeo Funding & Tenders según la [configuración de la aplicación](funding-agent/src/funding/config.yml). Después, Qwen3.5 genera el cuestionario a partir de los requisitos de participación que ha encontrado Crawlstr. Ambos pasos descargan modelos adicionales la primera vez.

```sh
export COMPOSE_PROJECT_NAME=funding-local LOAD_SAMPLE=0 APP_PORT=8502
docker compose up -d db ollama
docker compose run --rm --build crawler
docker compose run --rm --build questionnaire
docker compose up --build -d app
```

Para usar otro portal, se prepara `fuente.yml` con el [formato de Crawlstr](crawlstr/README.md) y se incluye `Eligibility criteria` en `agent.extraction`. Se sustituye la línea que ejecuta `crawler` por este comando.

```sh
docker compose run --rm --build -v "$PWD/fuente.yml:/tmp/fuente.yml:ro" crawler crawl /tmp/fuente.yml
```

Se abre [localhost:8502](http://localhost:8502) para explorar el nuevo catálogo. Para volver al de ejemplo, se ejecuta `docker compose down` y después `unset COMPOSE_PROJECT_NAME LOAD_SAMPLE APP_PORT` en la misma terminal.

## Ejecución con Python

Con el submódulo Crawlstr, PostgreSQL con el catálogo y Ollama con los modelos configurados, se puede iniciar la aplicación desde la raíz con [uv](https://docs.astral.sh/uv/).

```sh
cd funding-agent
uv sync
uv run python -m funding app
```

Para generar un cuestionario a partir de los requisitos del catálogo, se ejecuta `uv run python -m funding questionnaire` desde `funding-agent/`. Las preguntas comunes aparecen al principio de la búsqueda. Las más específicas ayudan a aclarar condiciones pendientes.

Para generar el cuestionario hace falta al menos una condición de partida. Para ver las preguntas, se abre una sesión nueva de Streamlit.

Se puede indicar otro archivo con `--config RUTA` antes del subcomando. Las opciones `questionnaire_model` y `questionnaire_context` afectan solo a la generación del cuestionario.

## Pruebas unitarias

Desde la raíz del repositorio se pueden ejecutar las pruebas de citas, elegibilidad y cuestionarios de Funding Agent y las de procesamiento de texto de Crawlstr.

```sh
(cd funding-agent && uv run poe test tests/test_citations.py tests/test_preliminary.py tests/test_questionnaire.py)
(cd crawlstr && uv run poe test tests/test_content.py)
```

## Evaluación y documentación

La [evaluación de seis fuentes](evaluation/analysis/benchmarks/panel/) compara la extracción, la búsqueda y las recomendaciones en cuatro idiomas. En [Evaluación](evaluation/) se reúnen los demás experimentos. La [memoria](docs/main.typ) se compila desde la raíz con Typst.

```sh
typst compile docs/main.typ docs/main.pdf
```
