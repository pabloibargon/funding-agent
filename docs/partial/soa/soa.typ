#import "template.typ": template

#show: template.with(
  subject: "Máster Universitario en Ciencia de Datos",
  title: "Sistema Multiagente Inteligente para la Extracción y Consulta de Convocatorias de Financiación Pública",
  subtitle: "Estado del arte",
  author: "Pablo Ibarlucea",
  date: datetime.today(),
  lang: "es",
  region: "es",
)

// Estilos de realce acordes a la identidad UOC
#let uoc-marine = rgb("#000078")
#let uoc-aqua = rgb("#73edff")
#let uoc-light-bg = rgb("#f0f8ff")
#show table.cell: set text(hyphenate: false)

#let callout(
  title: "",
  body,
  stroke-color: rgb("#bbf7d0"),
  bg-color: rgb("#f0fdf4"),
) = block(
  fill: bg-color,
  inset: 11pt,
  radius: 4pt,
  stroke: 1pt + stroke-color,
  width: 100%,
  spacing: 1.2em,
)[
  #if title != "" [*#title* \ #v(2pt)]
  #body
]

= Introducción y Metodología de Revisión Sistemática

El presente estado de la cuestión analiza el corpus científico y las soluciones tecnológicas contemporáneas que convergen en el problema de la vigilancia, análisis, emparejamiento (*matching*) y consulta interactiva de convocatorias de financiación pública en I+D+i. La complejidad de este ecosistema radica en la naturaleza tripartita del reto:
+ *Ingesta y parseo heterogéneo:* Concurrencia de portales web dinámicos a nivel europeo (_EU Funding & Tenders Portal_), nacional (_CDTI_) y autonómico (_SPRI_), junto a pliegos normativos no estructurados en formato PDF con tablas complejas y anexos técnicos.
+ *Comprensión y extracción en lenguaje jurídico-administrativo:* Densidad léxica, ambigüedad condicional y referencias cruzadas que dificultan el procesamiento mediante técnicas convencionales de Procesamiento de Lenguaje Natural (NLP).
+ *Recuperación garantista y personalización:* Necesidad de un sistema que recomiende ayudas con base en la elegibilidad real de la entidad y resuelva consultas complejas sin incurrir en alucinaciones factuales, proporcionando trazabilidad estricta a nivel de página y artículo normativo.

Para garantizar la cobertura y reproducibilidad del estudio, se ha seguido una adaptación de las directrices de revisión sistemática de la literatura en ingeniería de software propuestas por @kitchenham2007. Se consultaron bases de datos científicas de primer orden (*IEEE Xplore*, *ACM Digital Library*, *ScienceDirect*, *SpringerLink*, *Google Scholar* y el repositorio *arXiv* para literatura emergente sobre modelos de lenguaje grande y agentes autónomos), delimitando el periodo principal entre 2018 y 2026. Los criterios de inclusión exigieron investigaciones revisadas por pares o preprints de alto impacto centrados en:
- Sistemas de recomendación y matching de subvenciones públicas (*Grant Recommender Systems*).
- Extracción de información y modelos de lenguaje aplicados al dominio legal y administrativo (*Legal NLP* / *Legal Tech*).
- Arquitecturas multiagente basadas en LLMs (*LLM-based Multi-Agent Systems*).
- Generación Aumentada por Recuperación (*Retrieval-Augmented Generation* - RAG), con énfasis en fidelidad factual (*groundedness*) y mitigación de alucinaciones.


= Ingesta de Datos

== Evolución del Rastreo Web
El acceso programático a las fuentes de financiación pública presenta un grado de heterogeneidad extremo. Mientras que ciertas plataformas gubernamentales mantienen interfaces HTML renderizadas en servidor, los portales modernos como el *EU Funding & Tenders Portal* operan como aplicaciones de página única (_Single Page Applications_ - SPAs) construidas sobre frameworks reactivos (Angular, React), donde el contenido se hidrata de forma asíncrona mediante llamadas API internas protegidas por tokens de sesión o arquitecturas cerradas.

La extracción web se basa tradicionalmente en expresiones regulares, árboles DOM mediante XPath/CSS y autómatas de estados. Librerías consolidadas como `Scrapy` o `BeautifulSoup` destacan por su alta eficiencia en páginas estáticas; sin embargo, colapsan ante DOMs renderizados dinámicamente mediante JavaScript. El crawling en estas páginas más modernas exige motores de automatización de navegadores sin interfaz gráfica (_headless browsers_) como `Playwright` o `Puppeteer`, complementados con técnicas de intercepción de tráfico de red para capturar directamente los payloads JSON de las APIs subyacentes antes de su renderizado gráfico.

Asimismo, la dimensión ética y normativa de la recolección web (*Ethical Scraping*) ha cobrado especial relevancia. El cumplimiento de las directivas `robots.txt`, la gestión de retardos adaptativos (_politeness delays_) y la mitigación de sobrecarga mediante técnicas de contrapresión (_backpressure_) son imperativos metodológicos para preservar la disponibilidad de las sedes electrónicas públicas.

=== Web Scraping Agéntico

Más allá de la dicotomía entre parsers estáticos (XPath/CSS) y navegadores headless, la literatura reciente documenta una transición de paradigma hacia el *Web Scraping Inteligente o Agéntico*. Los cambios en estructura de una página web, nombres de clases ofuscados dinámicamente y arquitecturas Single Page Application (SPA) complejas, provocan la fragilidad y rotura constante de los scrapers tradicionales basados en reglas deterministas.

Para solventar esta degradación operativa, investigaciones como la de @deng2023mind2web formalizan el uso de agentes autónomos capaces de percibir y razonar sobre interfaces web dinámicas en tiempo real. Este enfoque, integrado hoy en herramientas como *Crawl4AI* o *browser-use*, permite transformar el DOM renderizado en secuencias estructuradas de acciones y contenido limpio:
+ *Resiliencia topológica:* El agente interpreta el propósito funcional de la interfaz en tiempo de ejecución, localizando heurísticamente elementos interactivos como paginaciones asíncronas, pestañas con criterios de elegibilidad y botones de descarga de bases reguladoras en PDF.
+ *Extracción guiada por esquemas:* El modelo extrae directamente los metadatos requeridos imponiendo restricciones tipadas formales (e.g., validación con esquemas Pydantic), filtrando elementos redundantes (scripts, menús de navegación) antes de la persistencia de datos.
+ *Recuperación adaptativa:* Ante alteraciones en el diseño de sedes electrónicas públicas (como el *EU Funding & Tenders Portal* o la plataforma de *SPRI*), el bucle de razonamiento y acción del agente adapta su navegación sin requerir la reescritura de selectores ni mantenimiento manual del código.

== Análisis de Maquetación (_Document Layout Analysis_)
Un posible cuello de botella de la ingesta no reside en los datos que podamos encontrar en la web, sino en el análisis de las bases reguladoras y anexos técnicos, publicados casi exclusivamente en formato PDF. A diferencia de los formatos basados en etiquetas semánticas (como HTML o XML), el estándar PDF está diseñado como un lenguaje de descripción visual de página basado en operadores vectoriales PostScript. Carece intrínsecamente de conceptos como párrafo, columna, encabezado o celda de tabla.

En la literatura de ingeniería documental y visión por computador, la transformación de PDFs a representaciones semánticamente estructuradas se aborda mediante dos paradigmas contrapuestos:
+ *Herramientas heurísticas basadas en flujo de texto y geometría:* Librerías como `PyPDF` y `pdfminer.six` extraen caracteres y coordenadas espaciales ($x, y$), intentando reconstruir líneas a partir de umbrales de distancia Euclidiana. Paquetes como `pdfplumber` extienden este enfoque reconociendo explícitamente rectángulos y líneas dibujadas para aislar tablas. Si bien ofrecen una ejecución computacionalmente ligera y determinista, presentan una fragilidad crítica frente a textos en múltiples columnas, tablas desprovistas de bordes continuos, celdas combinadas y fragmentación semántica inter-página.
+ *Modelos basados en Visión y Aprendizaje Profundo (Document AI):* El advenimiento de arquitecturas multimodales que procesan simultáneamente la imagen rasterizada del documento, el layout espacial 2D y el texto (mediante OCR integrado o incrustado) ha transformado la disciplina. Modelos como `LayoutLMv3` (@huang2022layoutlmv3) y aproximaciones visuales autoregresivas como `Nougat` (@blecher2023nougat) o `Donut` modelan explícitamente la estructura jerárquica del documento.

#table(
  columns: (1.2fr, 1.3fr, 1.3fr, 1.2fr),
  stroke: 0.5pt + rgb("#cbd5e1"),
  table.header(
    [*Paradigma*],
    [*Fundamento Técnico*],
    [*Ventajas en Bases Reguladoras*],
    [*Limitaciones Identificadas*],
  ),
  [Reglas y Geometría \ (`pdfplumber`, `PyMuPDF`)],
  [Análisis de primitivas vectoriales de texto y líneas de corte.],
  [Velocidad de inferencia, bajo coste computacional, determinismo.],
  [Falla en tablas complejas sin líneas, columnas asimétricas y notas al pie.],

  [Document AI Multimodal \ (`LayoutLMv3`)],
  [Atención cruzada multimodal (texto, coordenadas espaciales 2D e imagen).],
  [Excelente clasificación de bloques (títulos, listas, tablas normativas).],
  [Puede requerir fine-tuning sobre corpus legal y soporte intensivo de GPU.],

  [Visión-a-Texto de Extremo a Extremo \ (`Nougat`, `Donut`)],
  [Encoder visual (Swin Transformer) + Decoder autoregresivo a Markdown/LaTeX.],
  [Preserva la estructura lógica y fórmulas matemáticas complejas.],
  [Alto coste de cómputo por página; propensión a repeticiones y alucinaciones visuales.],
)

Para la casuística de las convocatorias públicas en España y Europa, donde conviven boletines oficiales perfectamente renderizados en texto nativo (p.ej., BOE, BOPV) con resoluciones escaneadas de administraciones locales, podríamos considerar una arquitectura de pipeline híbrida con canal principal determinista de alta velocidad y fallback a módulos de OCR (e.g. _Tesseract_).

= Procesamiento de Lenguaje Natural

== Características del Lenguaje Administrativo y Normativo
El texto de las bases reguladoras de subvenciones públicas pertenece a la tipología del lenguaje jurídico-administrativo (*legalese*). La lingüística computacional ha identificado rasgos estilísticos y sintácticos distintivos que degradan el rendimiento de los modelos NLP convencionales entrenados en textos estándar (@zhong2020nlp):
- *Estructura sintáctica hiperbólica:* Oraciones de longitud desproporcionada con anidamiento profundo de cláusulas coordinadas y subordinadas condicionales (e.g., *"Los beneficiarios a los que se refiere el apartado 2.a), siempre que no incurran en las prohibiciones del artículo 13..."*).
- *Polisemia de dominio y términos con carga legal:* Palabras de uso cotidiano adquieren interpretaciones técnicas rigurosas (e.g., "intensidad de ayuda", "efecto incentivador", "coste subvencionable", "empresa en crisis").
- *Referencias cruzadas y dispersión anafórica:* Un requisito de elegibilidad expresado en el Anexo I puede estar condicionado por una definición del Capítulo II, que a su vez remite al Reglamento (UE) n.º 651/2014 (RGEC).

== Modelos Preentrenados y LLMs
El tratamiento computacional de este corpus transitó inicialmente por la adaptación de modelos de lenguaje basados en el Transformer encoder bidireccional (@devlin2019bert). El trabajo seminal de @chalkidis2020legalbert demostró que el preentrenamiento continuo de BERT sobre corpus legales (*LEGAL-BERT*) reduce sustancialmente la perplejidad y maximiza el rendimiento en tareas de clasificación de cláusulas y Named Entity Recognition (NER) especializado frente a modelos genéricos.

Sin embargo, en tareas complejas de extracción de relaciones estructuradas y síntesis abstractiva, los modelos encoder resultan insuficientes. La literatura reciente se concentra en el empleo de Modelos de Lenguaje Grande (*Large Language Models* - LLMs). La capacidad de estos modelos para comprender instrucciones (*instruction-following*) y generar salidas serializadas bajo gramáticas formales estrictas ha revolucionado la Extracción de Información (*Information Extraction* - IE).

== Extracción de Información Estructurada (IE) y Reconocimiento de Entidades (NER)
La extracción de los atributos definitorios de una convocatoria pública abarca entidades cuantitativas y cualitativas críticas:
- *Criterios de elegibilidad:* Tipología jurídica (PYME, gran empresa, organismo de investigación), localización geográfica, sectores CNAE excluidos o admitidos.
- *Parámetros financieros:* Presupuesto global, cuantía máxima subvencionable, intensidad de ayuda (porcentaje sobre presupuesto elegible), modalidad (subvención a fondo perdido, préstamo reembolsable, anticipo reembolsable).
- *Plazos temporales:* Fecha y hora límite de solicitud, periodo de ejecución plurianual.
- *Nivel de Madurez Tecnológica (*TRL*):* Escala del 1 al 9 requerida para la propuesta.

Tradicionalmente, este problema se formulaba como etiquetado de secuencias utilizando esquemas BIO y arquitecturas BiLSTM-CRF. Hoy en día, la investigación se enfoca en prompts estructurados aplicados a LLMs que imponen esquemas de validación tipados. Esta aproximación mitiga drásticamente la extracción parcial de entidades complejas, permitiendo capturar no solo el valor escalar (e.g., `"500.000 €"`), sino su contexto modal (e.g., `"presupuesto mínimo por consorcio"` vs. `"presupuesto máximo por beneficiario individual"`).

=== GLiNER
Si bien los LLMs han demostrado capacidades sobresalientes en la extracción de información sin entrenamiento previo (*zero-shot IE*), su uso indiscriminado en producción presenta severos inconvenientes: alta latencia derivada de la decodificación secuencial token a token, elevado coste por volumen de tokens y propensión a errores de sintaxis en documentos extensos.

En este escenario, el trabajo seminal de @zaratiana2024gliner introduce *GLiNER* (*Generalist Model for Named Entity Recognition using Bidirectional Transformer*). A diferencia de los modelos NER tradicionales restringidos a tipologías estáticas (PERSONA, FECHA, LUGAR) o de los LLMs decoder-only pesados, GLiNER emplea un encoder bidireccional compacto que procesa de forma conjunta las etiquetas de interés y el texto fuente:
- *Arquitectura de emparejamiento bi-encoder:* Permite formular etiquetas arbitrarias de dominio legal-administrativo (e.g., `"plazo_presentacion"`, `"presupuesto_maximo_pyme"`, `"intensidad_ayuda_fondo_perdido"`, `"codigo_cnae_excluido"`) sin necesidad de reentrenar los pesos del modelo.
- *Extracción paralela a nivel de spans:* A diferencia de los LLMs, computa las probabilidades de todas las entidades en una única pasada hacia adelante (*single forward pass*), alcanzando inferencias en decenas de milisegundos y posibilitando su ejecución en CPU o hardware de consumo.

Experimentalmente, GLiNER ha probado superar a modelos LLM de miles de millones de parámetros en benchmarks zero-shot de NER, erigiéndose como un componente de extracción idóneo para pre-etiquetar metadatos normativos de forma barata, reproducible y desacoplada del pipeline conversacional.

GLiNer sigue evolucionando con el lanzamiento reciente, en Septiembre de 2026, de GLiNER2.5

=== Ontología
En paralelo a la extracción de entidades discretas, la investigación en *Knowledge Engineering* destaca el rol de la extracción automática de ontologías (*Ontology Learning and Population*) a partir de corpus no estructurados. Al procesar convocatorias públicas complejas, las entidades extraídas adquieren su auténtica utilidad cuando se estructuran bajo un modelo formal (e.g., taxonomías RDF/OWL) que define relaciones inequívocas (e.g., `esSubtipoDe`, `excluyeBeneficiario`, `requiereNivelTRL`).

El poblamiento dinámico de estas ontologías no solo sirve de base estructurada para la base de datos, sino que actúa como una *guía formal de desambiguación* para los asistentes conversacionales: constriñe el espacio de respuesta del agente, posibilita el razonamiento deductivo determinista (evitando que el modelo tenga que "adivinar" si una empresa de 45 empleados es PYME o Mediana según la norma) y garantiza una respuesta libre de inconsistencias lógicas.

= Sistemas Multiagente Autónomos

== Agentes Inteligentes

Un agente autónomo impulsado por LLM trasciende la inferencia pasiva texto-a-texto al incorporar mecanismos de percepción, memoria de trabajo, razonamiento deliberativo y ejecución de herramientas externas (*tool use*). El marco fundacional _ReAct_ (*Reason + Act*) propuesto por @yao2023react demostró que intercalar pasos de razonamiento verbalizado ("Thoughts") con llamadas a acciones externas ("Actions") y lecturas del entorno ("Observations") reduce los errores de propagación y mejora la resolución de problemas lógicos.

Posteriormente, esquemas reflexivos como _Reflexion_ (@shinn2023reflexion) introdujeron retroalimentación verbal dinámica y memoria episódica, permitiendo que el agente evalúe su propia salida, identifique incongruencias y refine su plan de ejecución de manera iterativa sin requerir un reentrenamiento de pesos.

== Colaboración Multiagente
A medida que la complejidad del flujo operativo aumenta, los sistemas basados en un único agente monopolítico exhiben degradación de atención, deriva de contexto e inestabilidad en la toma de decisiones. La literatura converge hacia los *Sistemas Multiagente* (*Multi-Agent Systems* - MAS), donde agentes especializados interactúan bajo roles claramente tipificados (@wang2024agentsurvey).

#callout(
  title: "Patrones de Coordinación Multiagente en la Literatura",
  stroke-color: rgb("#818cf8"),
  bg-color: rgb("#f5f3ff"),
)[
  - *Arquitectura Jerárquica (Supervisor / Workers):* Un agente orquestador descompone el objetivo global en subtareas atómicas, asigna cada una a agentes especialistas y sintetiza los resultados intermedios.
  - *Arquitectura en Grafo Dirigido Acíclico o Cíclico (State Graph):* El flujo de información se modela como una máquina de estados determinista donde cada nodo representa un agente y las aristas definen condiciones lógicas de transición basadas en el estado global.
  - *Colaboración por Diálogo y Debate (Peer-to-Peer):* Agentes con objetivos contrapuestos (e.g., agente redactor vs. agente crítico o validador) debaten iterativamente hasta alcanzar un consenso que satisfaga las restricciones lógicas.
]


= RAG y Sistemas Conversacionales Garantistas

== Taxonomía RAG
La Generación Aumentada por Recuperación (*Retrieval-Augmented Generation* - RAG), introducida formalmente por @lewis2020rag, resuelve la desactualización temporal del conocimiento paramétrico de los LLMs y reduce sustancialmente el riesgo de alucinaciones factuales. La taxonomía establecida por @gao2023ragsurvey categoriza la evolución de estos sistemas en tres generaciones:
+ *Naive RAG:* Pipeline secuencial tradicional: fragmentación en trozos fijos (*chunking*), generación de embeddings, recuperación vectorial por similitud coseno del top-$k$ de fragmentos y concatenación directa en el prompt del generador. Este enfoque sufre de baja precisión de recuperación, fragmentación semántica de contextos extensos y susceptibilidad a información superflua o contradictoria.
+ *Advanced RAG:* Introduce pre-procesamiento y post-procesamiento. Integra estrategias de refinamiento de la consulta (como descomposición de preguntas, expansión con pseudo-relevancia o _HyDE_ - *Hypothetical Document Embeddings*), índices jerárquicos y etapas de re-clasificación neuronal (*reranking*).
+ *Modular RAG:* Supera la arquitectura rígida incorporando módulos intercambiables de enrutamiento dinámico, memoria contextual, verificación cruzada y orquestación adaptativa entre múltiples fuentes estructuradas y no estructuradas.

== Estrategias de Chunking
El tamaño y la frontera de corte de los fragmentos textuales (*chunks*) constituyen la decisión de mayor impacto en un pipeline RAG. Las estrategias ingenuas basadas en conteos arbitrarios de tokens (e.g., fragmentos de 512 tokens con solapamiento de 50 tokens) fragmentan artículos normativos de forma catastrófica: una condición de elegibilidad puede quedar escindida de su penalización o de su sujeto de aplicación.

En el ámbito del *Legal NLP*, la investigación ha validado las técnicas de *chunking jerárquico y estructural* (@hindi2025survey). Este método aprovecha la división formal de los documentos legales (Títulos, Capítulos, Artículos, Apartados y Anexos), convirtiendo cada unidad jurídica completa en un nodo dentro de una estructura de árbol. Los embeddings se generan a nivel de artículo individual o cláusula atómica, pero al momento de la recuperación, el sistema expande el contexto recuperando el nodo padre o los metadatos estructurales asociados, garantizando que el LLM reciba la unidad de sentido íntegra.

== Recuperación Híbrida y Re-ranking
En consultas técnicas sobre ayudas públicas, la búsqueda semántica basada exclusivamente en embeddings densos resulta con frecuencia insuficiente. Por ejemplo, una búsqueda por un código CNAE específico (e.g., `"CNAE 6201"`) o por el acrónimo de un programa (e.g., `"NEOTEC"`, `"HAZITEK"`, `"EIC Accelerator"`) puede fallar en el espacio latente si el modelo de embeddings prioriza conceptos semánticamente cercanos (e.g., "ayudas al desarrollo de software") pero ignora el emparejamiento léxico exacto indispensable a nivel normativo.

Para solventar esta debilidad, la comunidad científica aboga por la *Recuperación Híbrida* (*Hybrid Search*), la cual combina:
+ *Recuperación Léxica:* Mediante algoritmos basados en frecuencia invertida y saturación de términos como BM25 (@robertson2009bm25) o modelos aprendidos como SPLADE, que garantizan la coincidencia exacta de códigos, siglas y cantidades numéricas.
+ *Recuperación Semántica:* Mediante modelos bi-encoder basados en transformadores (e.g., `text-embedding-3`, `bge-large`, `e5-mistral`), que capturan la intención abstracta del solicitante.

La fusión de ambos conjuntos de candidatos se formaliza habitualmente mediante el algoritmo *Reciprocal Rank Fusion* (RRF) propuesto por @cormack2009rrf:

$ "RRF_Score"(d \in D) = sum_{m in M} frac{1}{k + r_m(d)} $

donde $M$ representa el conjunto de métodos de recuperación (semántica y léxica), $r_m(d)$ es la posición en el ranking del documento $d$ según el método $m$, y $k$ es una constante de suavizado (habitualmente fijada en $60$).

Posteriormente, los candidatos consolidados se someten a una fase de *Re-ranking* con modelos *Cross-Encoder* (e.g., `bge-reranker-large`, `Cohere Rerank`). A diferencia de los bi-encoders que procesan consulta y documento de forma desacoplada, el cross-encoder evalúa la interacción atencional completa entre todos los tokens de la consulta y del fragmento candidato simultáneamente, computando una probabilidad precisa de relevancia al coste de un mayor cómputo sobre un conjunto reducido de fragmentos.

== GraphRAG
A pesar de la eficacia demostrada por el RAG jerárquico e híbrido, los enfoques vectoriales tradicionales presentan una limitación denominada en la literatura como "ceguera global" (*global sensemaking failure*). La similitud coseno en espacios latentes sobresale recuperando fragmentos locales que responden a preguntas atómicas y acotadas (e.g., _"¿Cuál es el porcentaje de anticipo de la ayuda XXX?"_), pero colapsa cuando la consulta exige "conectar puntos dispersos" (*connecting the dots*) a lo largo de decenas de documentos o comprender la estructura relacional completa del ecosistema (e.g., _"¿Qué líneas de ayuda autonómicas de SPRI presentan incompatibilidad expresa con la cofinanciación de proyectos en cascada de Horizon Europe?"_).

Para resolver esta fragmentación, @edge2024graphrag formularon el paradigma *GraphRAG*, el cual combina la extracción recursiva de grafos de conocimiento mediante modelos de lenguaje con la síntesis jerárquica de comunidades:
+ *Construcción del Grafo de Conocimiento:* Durante la fase de indexación, un LLM extrae sistemáticamente entidades tipadas (organismos concedentes, convocatorias, requisitos de solvencia, tipologías de gasto subvencionable) y relaciones dirigidas con descripciones contextuales de su vínculo jurídico o de compatibilidad.
+ *Detección de Comunidades (Algoritmo de Leiden):* Sobre la topología de red resultante, se aplica el algoritmo de Leiden para agrupar nodos en comunidades fuertemente conectadas a través de diferentes niveles de resolución jerárquica.
+ *Resumen Comunitario Precomputado:* Para cada comunidad detectada en el grafo, se sintetiza y precomputa un resumen estructurado a nivel macro que encapsula los temas y dependencias subyacentes sin necesidad de saturar la ventana de contexto.

Esta arquitectura aporta una capacidad analítica diferencial frente al RAG convencional: habilita tanto la búsqueda local (*Local Search*, navegando las relaciones directas de una convocatoria o entidad concreta) como la búsqueda global (*Global Search*, respondiendo a preguntas transversales a partir de los resúmenes comunitarios), garantizando que las incompatibilidades o sinergias dispersas en múltiples boletines oficiales queden plenamente articuladas durante la recuperación.

== Mitigación de Alucinaciones y Trazabilidad Documental
En el contexto de la administración pública y la solicitud de ayudas, el coste de una alucinación generativa es inasimilable: una empresa que presente una propuesta basándose en una intensidad de subvención ficticia o en un plazo de entrega erróneo puede incurrir en pérdidas financieras sustanciales y costes de oportunidad irreparables.

La literatura define *Groundedness* (o anclaje factual) como el grado en que cada afirmación generada por el LLM se deriva de forma demostrable y exclusiva del contexto documental proporcionado. Para implementar un RAG estrictamente garantista, se requieren tres salvaguardas arquitectónicas:
+ *Inyección de restricciones negativas en el promp del sistema:* El modelo debe tener explícitamente vedada la utilización de su conocimiento paramétrico preentrenado si este no está respaldado por los fragmentos recuperados.
+ *Citación granular obligatoria:* El pipeline exige que cada respuesta asocie cada frase o aseveración a un identificador único de fragmento, mapeado a su vez con la página del PDF original, el artículo normativo y la URL oficial de la sede electrónica.
+ *Guarda railes semánticos:* Mecanismos de verificación post-generación (utilizando herramientas como _NeMo Guardrails_ o evaluadores LLM-as-a-judge dedicados) que calculan si el texto generado presenta inferencias no respaldadas o contradicciones lógicas frente a la evidencia recuperada.

== Evaluación
La evaluación empírica de un sistema RAG no puede depender exclusivamente de pruebas cualitativas no sistemáticas. Frameworks contemporáneos como *Ragas* (@es2023ragas) han formalizado un conjunto de métricas independientes de referencias humanas para evaluar de manera desacoplada los componentes de recuperación y de generación:
- *Métricas del Subsistema de Recuperación:*
  - *Context Recall:* Proporción de información relevante necesaria para responder a la consulta que fue efectivamente recuperada en los fragmentos de contexto.
  - *Context Precision:* Razón entre los fragmentos relevantes recuperados y el total de fragmentos devueltos en el contexto, evaluando si el ranking prioriza la evidencia pertinente.
- *Métricas del Subsistema de Generación:*
  - *Faithfulness (Fidelidad / Ausencia de Alucinación):* Mide el porcentaje de afirmaciones en la respuesta generada que pueden inferirse directamente del contexto recuperado. Se formula como:
    $
      "Faithfulness" = frac{| "Afirmaciones respaldadas por el contexto" |}{| "Total de afirmaciones emitidas" |}
    $
  - *Answer Relevance:* Mide la pertinencia de la respuesta respecto a la consulta original planteada por el usuario, penalizando respuestas evasivas o que introducen temáticas no solicitadas.


= Sistemas de Recomendación

El emparejamiento automatizado entre oportunidades de financiación y perfiles de investigación o empresariales (*Grant Recommendation*) es un área de creciente interés académico. Investigaciones tempranas abordaron este desafío aplicando modelos clásicos de Recuperación de Información y filtrado colaborativo sobre bases de datos científicas como PubMed y repositorios de los _National Institutes of Health_ (NIH) o la _National Science Foundation_ (NSF).

No obstante, como señalan @yaseen2023nih, el filtrado colaborativo presenta severas deficiencias en este dominio debido a la extrema escasez de datos históricos de interacción pública (la mayoría de las solicitudes de subvenciones fallidas o concedidas están sujetas a secreto comercial y confidencialidad administrativa) y al recurrente problema del *arranque en frío* (*cold start*), puesto que cada nueva convocatoria posee una vigencia temporal efímera (a menudo de entre 30 y 60 días) que impide la acumulación histórica de interacciones.

Por consiguiente, la literatura se decanta decididamente por enfoques de *filtrado basado en contenido* (*Content-Based Filtering*) y representación semántica profunda.

La idoneidad de una entidad respecto a una convocatoria pública no se fundamenta únicamente en la concordancia temática de sus proyectos, sino en el cumplimiento inexorable de restricciones jurídico-económicas formales. La literatura contemporánea divide el proceso de matching en dos fases operativas:

+ *Filtros Deterministas Duros (Hard Filtering - Reglas Lógicas):*
  Constituyen condiciones sine qua non de elegibilidad jurídica. Si una empresa incumple uno solo de estos criterios, la postulación resulta legalmente inválida, con independencia de su afinidad técnica:
  - *Tamaño y Categoría Empresarial:* Clasificación reglamentaria según la Recomendación 2003/361/CE de la Comisión Europea (microempresa, pequeña, mediana o gran empresa), computando volumen de negocio, balance general y personal equivalente a jornada completa (UTA).
  - *Sectores de Actividad Excluidos:* Validación frente a listas de códigos CNAE / NACE vetados en las bases (p.ej., sector inmobiliario, producción primaria o industrias extractivas).
  - *Capacidad Financiera y Condiciones Especiales:* Comprobación de no hallarse en situación de "empresa en crisis" o con obligaciones tributarias pendientes.

+ *Emparejamiento Semántico Blando (Soft Matching - Afinidad y Ponderación):*
  Una vez superado el cribado duro, se evalúa el encuadre científico-tecnológico y temático entre la memoria técnica del solicitante (o su catálogo de proyectos previos) y el texto descriptivo de los objetivos de la ayuda.

La función global de afinidad puede modelarse mediante una formulación híbrida ponderada:

$
  S_"global"(E, C) = cases(
                                0 & "si " exists i: R_i(E, C) = 0 \
    sum_{j=1}^m w_j dot s_j(E, C) & "en caso contrario"
  )
$

donde $E$ representa el perfil de la entidad, $C$ la convocatoria de ayuda, $R_i$ representa la $i$-ésima regla booleana de elegibilidad legal obligatoria, $s_j(E, C) in [0, 1]$ es la puntuación de similitud semántica o métrica parcial para el criterio $j$ (e.g., similitud coseno de embeddings de áreas temáticas, alineación de TRL, disponibilidad presupuestaria), y $w_j$ son los pesos normalizados ($sum w_j = 1$) configurables de forma interactiva por el usuario.

== Caso de estudio: Netflix
El ámbito de los sistemas de recomendación industriales está viviendo una transformación metodológica estructural que arroja valiosas lecciones para el diseño del matching de convocatorias públicas. Durante décadas, el estándar de la industria —encabezado por plataformas a escala masiva como Netflix— descansó en el aprendizaje automático clásico: arquitecturas de factorización de matrices, modelos de filtrado colaborativo profundo y clasificadores de ranking con miles de variables artesanales (*hand-crafted features*) sobre usuarios, elementos y contextos temporales.

No obstante, como revelaron recientemente @li2026genrec con la presentación de *GenRec* (el motor de recomendación nativo en LLMs de Netflix), este enfoque clásico presenta un cuello de botella insostenible de escalabilidad ante nuevos casos de uso y catálogos dinámicos: requiere semanas de reingeniería de características, reentrenamientos costosos y sufre gravemente ante la dispersión de interacciones y el arranque en frío.

GenRec formaliza el cambio fundamental de la disciplina: de la ingeniería de características (_feature engineering_) a la ingeniería de contexto (_context engineering_). En este nuevo paradigma:
- El historial de la entidad, sus atributos cualitativos y las restricciones del catálogo ya no se transforman en vectores continuos opacos mediante tablas de embeddings independientes, sino que se verbalizan directamente en un espacio semántico compartido guiado por texto en lenguaje natural.
- El modelo base (un LLM adaptado) genera representaciones latentes profundas del contexto del usuario ejecutando inferencia en modo _prefill-only_ (sin el coste de decodificación token a token), las cuales alimentan una capa de puntuación consciente del catálogo (*catalog-aware ranking head*).

= Conclusiones

A la luz de la revisión realizada, se constata que la literatura científica y técnica ha tratado cada uno de estos desafíos de forma fragmentada y como problemas independientes: existen investigaciones avanzadas en scraping agéntico, modelos especializados de extracción en Legal NLP, propuestas aisladas de recomendación de ayudas y arquitecturas RAG para mitigación de alucinaciones.

Sin embargo, no existe un sistema integral que articule y conecte todas estas piezas en una solución completa de extremo a extremo (_end-to-end_).

Este Trabajo de Fin de Máster se sitúa precisamente en dicha brecha de integración: diseñar, implementar y validar una arquitectura unificada que combine la recolección multi-portal, el análisis de pliegos normativos, el emparejamiento multicriterio y la consulta conversacional garantista bajo un marco multiagente cohesivo.

#bibliography(
  "references-soa.bib",
  title: "Referencias Bibliográficas",
  style: "apa",
)
