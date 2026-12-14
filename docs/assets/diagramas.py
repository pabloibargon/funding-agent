"""Regenera los diagramas de la memoria con python docs/assets/diagramas.py."""

import re
from html import escape
from pathlib import Path

ROOT = Path(__file__).parent
NAVY = "#122e60"
TEAL = "#006d75"
INK = "#203b54"
LINE = "#286b86"
BLUE = "#eaf2fc"
MINT = "#def5f1"
GOLD = "#925010"
SAND = "#fff2dd"
WHITE = "#ffffff"

# Pictogramas de trazo uniforme, en una cuadrícula de 24 unidades.
ICONS = {
    "web": "M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0 M2 12h20 M12 2c-6 5-6 15 0 20c6-5 6-15 0-20",
    "person": "M16 7a4 4 0 1 1-8 0a4 4 0 1 1 8 0 M4 21v-2a6 6 0 0 1 6-5h4a6 6 0 0 1 6 5v2",
    "document": "M5 2h9l5 5v15H5Z M14 2v6h5 M9 12h6 M9 16h6",
    "list": "M8 5h13M8 12h13M8 19h13 M3 5h.3 M3 12h.3 M3 19h.3",
    "check": "M4 13l5 5L20 6",
    "stop": "M9 2h6l7 7v6l-7 7H9l-7-7V9Z M8 12h8",
    "chat": "M3 3h18v14H10l-6 5v-5H3Z M8 8h8 M8 12h5",
}


class Diagram:
    def __init__(self, height, width=1100):
        self.parts = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
            f'<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10Z" fill="{LINE}"/></marker></defs>',
        ]

    def text(self, x, y, value, size=22, color=INK, bold=False, anchor="middle"):
        weight = "bold" if bold else "normal"
        self.parts.append(
            f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="DejaVu Sans" font-size="{size}" fill="{color}" font-weight="{weight}">{escape(value)}</text>'
        )

    def rect(self, x, y, w, h, fill, r=14, stroke="none"):
        self.parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="2"/>'
        )

    def icon(self, name, x, y, color=TEAL, size=36):
        self.parts.append(
            f'<path d="{ICONS[name]}" transform="translate({x - size / 2} {y - size / 2}) scale({size / 24})" fill="none" stroke="{color}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/>'
        )

    def edge(self, path, both=False, dashed=False, arrow=True):
        attrs = ' marker-start="url(#arrow)"' if both else ""
        if arrow:
            attrs += ' marker-end="url(#arrow)"'
        if dashed:
            attrs += ' stroke-dasharray="9 7"'
        self.parts.append(
            f'<path d="{path}" fill="none" stroke="{LINE}" stroke-width="3" stroke-linejoin="round"{attrs}/>'
        )

    def cylinder(self, x, y, w, h, depth):
        mid = y + depth
        self.parts.append(
            f'<path d="M{x} {mid}v{h - 2 * depth}a{w / 2} {depth} 0 0 0 {w} 0V{mid}Z" fill="{MINT}" stroke="{TEAL}" stroke-width="2.5"/>'
        )
        self.parts.append(
            f'<ellipse cx="{x + w / 2}" cy="{mid}" rx="{w / 2}" ry="{depth}" fill="#9ae2da" stroke="{TEAL}" stroke-width="2.5"/>'
        )

    def save(self, name):
        (ROOT / f"{name}.svg").write_text(
            "\n".join(self.parts + ["</svg>", ""]), encoding="utf-8"
        )

    # Coordenadas en el centro de cada símbolo del diagrama de flujo.
    def decision(self, x, y, first, second):
        self.parts.append(
            f'<path d="M{x} {y - 91}l163 91-163 91-163-91Z" stroke="{TEAL}" fill="{MINT}" stroke-width="2.5"/>'
        )
        self.text(x, y - 5, first, 22, TEAL, True)
        self.text(x, y + 23, second, 22, TEAL, True)

    def action(self, x, y, first, second):
        self.rect(x - 140, y - 48, 280, 96, BLUE, 5)
        self.rect(x - 140, y - 48, 6, 96, "#4779b7", 2)
        self.text(x + 3, y - 6, first, 23, NAVY, True)
        self.text(x + 3, y + 25, second, 22, INK)

    def terminal(self, x, y, title, success):
        fill, ink, icon = (TEAL, WHITE, "check") if success else (SAND, GOLD, "stop")
        self.rect(x - 146, y - 40, 292, 80, fill, 40)
        self.icon(icon, x - 109, y, ink, 31)
        self.text(x + 19, y + 8, title, 22, ink, True)

    def branch(self, path, x, y, yes):
        self.edge(path)
        self.text(x, y, "Sí" if yes else "No", 21, TEAL if yes else GOLD, True)


def architecture():
    d = Diagram(474)
    for x, icon, source, app, first, second in [
        (
            170,
            "web",
            "Portales públicos",
            "Crawlstr",
            "Rastreo de listados",
            "y extracción de datos",
        ),
        (
            930,
            "person",
            "Solicitante",
            "Funding Agent",
            "Recomendación y",
            "consulta de ayudas",
        ),
    ]:
        d.icon(icon, x - (132 if icon == "web" else 94), 35)
        d.text(x + 24, 43, source, 24, NAVY, True)
        d.edge(f"M{x} 67V140", both=icon == "person")
        d.rect(x - 153, 142, 306, 138, NAVY)
        d.text(x, 186, app, 28, WHITE, True)
        d.text(x, 223, first, 23, WHITE)
        d.text(x, 254, second, 23, WHITE)
        d.edge(f"M{x} 281V359", dashed=True)

    d.cylinder(395, 84, 310, 234, 24)
    d.text(550, 176, "PostgreSQL", 28, TEAL, True)
    d.text(550, 207, "con pgvector", 22, TEAL)
    d.text(550, 249, "Catálogo, evidencias", 22)
    d.text(550, 278, "y cuestionario", 22)
    d.edge("M324 211H392")
    d.edge("M708 211H775", both=True)
    d.rect(17, 361, 1066, 106, BLUE)
    d.text(550, 403, "Servicios de inferencia compartidos", 25, NAVY, True)
    d.text(
        550,
        442,
        "Decisión, generación de texto, representación vectorial y extracción de entidades",
    )
    d.save("arquitectura")


def loop():
    d = Diagram(581)
    d.rect(61, 62, 228, 76, NAVY, 38)
    d.text(175, 108, "Inicio", 25, WHITE, True)
    d.edge("M290 100H384")
    d.decision(550, 100, "¿Objetivo", "cumplido?")
    d.branch("M715 100H777", 746, 82, True)
    d.terminal(925, 100, "Objetivo logrado", True)
    d.branch("M550 193V239", 581, 222, False)
    d.action(550, 289, "Revisar el estado", "y las acciones")
    d.edge("M550 338V386")
    d.decision(550, 480, "¿Quedan pasos", "y acciones?")
    d.branch("M715 480H777", 746, 462, False)
    d.terminal(925, 480, "Fin sin éxito", False)
    d.branch("M385 480H317", 351, 462, True)
    d.action(175, 480, "Elegir y ejecutar", "una acción")
    d.edge("M175 431V339")
    d.action(175, 289, "Registrar intento", "y posibles errores")
    d.edge("M175 240V211Q175 191 195 191H320Q340 191 340 171V100", arrow=False)
    d.rect(334, 94, 12, 12, LINE, 6)
    d.save("bucle_agente")


def navigation():
    d = Diagram(603)
    d.action(175, 100, "Detectar grupos", "y evaluar muestras")
    d.edge("M316 100H384")
    d.decision(550, 100, "¿Grupo", "válido?")
    d.branch("M550 193V205Q550 221 534 221H191Q175 221 175 205V150", 587, 209, False)
    d.text(352, 205, "Seguir explorando", 21, LINE)
    d.branch("M715 100H783", 749, 82, True)
    d.action(925, 100, "Compilar", "el localizador")
    d.edge("M925 149V251")
    d.decision(925, 345, "¿Selección", "exacta?")
    d.branch("M760 345H692", 726, 327, True)
    d.action(550, 345, "Probar el avance", "y revisar el listado")
    d.edge("M409 345H340")
    d.decision(175, 345, "¿Avance", "reutilizable?")
    d.branch("M175 438V511", 206, 484, True)
    d.terminal(175, 553, "Guardar recorrido", True)
    d.branch("M925 438V511", 956, 484, False)
    d.terminal(925, 553, "Primera página", False)
    d.branch(
        "M258 392L351 444Q369 454 369 472V533Q369 553 389 553H777", 323, 409, False
    )
    d.save("navegacion")


def extraction():
    d = Diagram(488)
    lanes = [
        (
            280,
            BLUE,
            NAVY,
            "list",
            "Resúmenes del portal",
            [
                "Proponer etiquetas con el generador",
                "Evaluar el esquema en la muestra",
                "Extraer valores y posiciones con GLiNER",
            ],
        ),
        (
            820,
            MINT,
            TEAL,
            "document",
            "Fichas y anexos",
            [
                "Buscar fragmentos por similitud",
                "Localizar los pasajes pertinentes",
                "Eliminar duplicados y filtrar por relevancia",
            ],
        ),
    ]
    for x, fill, color, icon, title, steps in lanes:
        d.rect(x - 254, 10, 508, 296, fill)
        d.rect(x - 254, 10, 508, 78, color)
        d.rect(x - 254, 61, 508, 27, color, 0)
        d.icon(icon, x - 210, 49, WHITE, 36)
        d.text(x + 18, 58, title, 25, WHITE, True)
        for i, step in enumerate(steps):
            d.text(x, 136 + 69 * i, step)
            if i < 2:
                d.edge(f"M{x} {148 + 69 * i}v29")
    d.edge("M280 307V334Q280 351 297 351H407Q424 351 424 368V386")
    d.edge("M820 307V334Q820 351 803 351H693Q676 351 676 368V386")
    d.rect(234, 388, 632, 94, NAVY, 47)
    d.text(550, 426, "Metadatos del registro", 25, WHITE, True)
    d.text(550, 460, "Campos descubiertos y evidencias con su fuente", 22, WHITE)
    d.save("extraccion")


def consultation():
    d = Diagram(619)
    d.parts.append(f'<path d="M56 246H335L294 372H15Z" fill="{NAVY}"/>')
    d.icon("chat", 175, 284, WHITE, 38)
    d.text(175, 338, "Pregunta", 25, WHITE, True)
    d.edge("M175 245V150")
    d.action(175, 100, "Buscar pasajes", "de la convocatoria")
    d.edge("M316 100H384")
    d.decision(550, 100, "¿Hay", "pasajes?")
    d.branch("M715 100H783", 749, 82, True)
    d.action(925, 100, "Generar texto", "con citas literales")
    d.branch("M550 193V267", 582, 237, False)
    d.terminal(550, 309, "Abstenerse", False)
    d.edge("M925 149V215")
    d.decision(925, 309, "¿Formato", "válido?")
    d.branch("M760 309H698", 729, 291, False)
    d.branch("M925 402V468", 957, 442, True)
    d.action(925, 518, "Verificar citas", "y aplicabilidad")
    d.edge("M784 518H716")
    d.decision(550, 518, "¿Hay evidencia", "verificada?")
    d.branch("M550 425V351", 582, 395, False)
    d.branch("M385 518H323", 354, 500, True)
    d.terminal(175, 518, "Responder y citar", True)
    d.save("consulta")


def recommendation():
    d = Diagram(620)
    d.rect(20, 15, 500, 94, NAVY)
    d.text(270, 53, "Descripción del solicitante", 25, WHITE, True)
    d.text(270, 86, "Actividad, proyectos e intereses", 22, WHITE)
    d.rect(580, 15, 500, 94, TEAL)
    d.text(830, 53, "Respuestas al cuestionario", 25, WHITE, True)
    d.text(830, 86, "Características de la entidad y el proyecto", 22, WHITE)

    d.edge("M270 110V155")
    d.edge("M830 110V270")
    d.rect(20, 157, 500, 110, BLUE)
    d.text(270, 199, "Recuperación semántica", 25, NAVY, True)
    d.text(270, 239, "Descripción y resúmenes - hasta 100", 22)
    d.edge("M270 268V314")
    d.edge("M520 212H545V330H578")
    d.edge("M270 110V126H550V299H578")

    d.rect(20, 316, 500, 110, BLUE)
    d.text(270, 357, "Afinidad semántica", 25, NAVY, True)
    d.text(270, 397, "Distancia coseno transformada en A", 22)
    d.rect(580, 273, 500, 153, MINT)
    d.text(830, 313, "Evaluación de elegibilidad", 25, TEAL, True)
    d.text(830, 349, "Perfil y condiciones de cada candidato", 22)
    d.text(830, 388, "Estado y puntuación de elegibilidad E", 22)

    d.edge("M270 427V468H410V508")
    d.edge("M830 427V468H690V508")
    d.rect(240, 510, 620, 100, NAVY, 20)
    d.text(550, 550, "Ordenación y presentación", 25, WHITE, True)
    d.text(550, 588, "Combinar A y E - ocultar incompatibilidades", 22, WHITE)
    d.save("recomendacion")


def schema_tables():
    schema = (
        ROOT.parent.parent / "crawlstr/src/crawlstr/records/schema.sql"
    ).read_text()
    for name, body in re.findall(
        r"CREATE TABLE IF NOT EXISTS (\w+) \((.*?)\n\);", schema, re.DOTALL
    ):
        composite = re.search(r"PRIMARY KEY \(([^)]+)\)", body)
        pk = composite[1].split(", ") if composite else []
        fields = []
        for line in body.splitlines():
            line = line.strip().rstrip(",")
            if not line or line.startswith(("PRIMARY", "UNIQUE")):
                continue
            field, kind, *_ = line.split()
            flags = []
            if "PRIMARY KEY" in line or field in pk:
                flags.append("PK")
            if "REFERENCES" in line:
                flags.append("FK")
            if "UNIQUE" in line:
                flags.append("UQ")
            fields.append(
                (field, kind.replace("({dimensions})", "(d)"), " ".join(flags))
            )
        yield name, fields


def database():
    d = Diagram(823, 1200)
    # El color de la cabecera distingue las tablas de asociación.
    positions = {
        "records": (10, 10),
        "detail_sections": (423, 10),
        "section_document": (836, 10),
        "documents": (836, 211),
        "section_chunk": (10, 390),
        "content_chunk": (423, 570),
        "document_chunk": (836, 506),
    }
    for name, fields in schema_tables():
        x, y = positions[name]
        color = TEAL if name.startswith(("section_", "document_")) else NAVY
        d.rect(x, y, 354, 56 + 32 * len(fields), WHITE, 10, "#abc4d8")
        d.rect(x, y, 354, 48, color, 10)
        d.rect(x, y + 24, 354, 24, color, 0)
        d.text(x + 16, y + 32, name, 23, WHITE, True, "start")
        for i, (field, kind, keys) in enumerate(fields):
            baseline = y + 74 + 32 * i
            if i % 2:
                d.rect(x + 2, baseline - 23, 350, 32, "#f0f6fb", 0)
            d.text(x + 14, baseline, field, 19, INK, False, "start")
            d.text(x + 340, baseline, kind, 19, LINE, False, "end")
            if keys:
                d.text(x + 215, baseline, keys, 17, TEAL, True)
    # Cada flecha parte de la tabla que contiene la clave foránea.
    d.edge("M422 116H366")
    d.edge("M835 84H779")
    d.edge("M1013 131V209")
    d.edge("M530 291V346H806V244H779")
    d.text(665, 333, "parent_id → id", 20, LINE)
    d.edge("M187 389V319H466V293")
    d.edge("M365 496H394V644H421")
    d.edge("M835 612H806V644H779")
    d.edge("M1013 505V429")
    d.cylinder(32, 588, 86, 111, 12)
    d.text(145, 637, "PostgreSQL", 24, NAVY, True, "start")
    d.text(145, 669, "con pgvector", 22, TEAL, False, "start")
    for x, key, description in [
        (90, "PK", "Clave primaria"),
        (364, "FK", "Clave foránea"),
        (635, "UQ", "Valor único"),
        (892, "d", "Dimensión del vector"),
    ]:
        d.rect(x - 26, 740, 52, 36, MINT, 7)
        d.text(x, 765, key, 20, TEAL, True)
        d.text(x + 38, 765, description, 21, NAVY, False, "start")
    d.text(
        600,
        805,
        "Las flechas apuntan a la tabla referenciada. Las cabeceras verdes indican tablas de asociación.",
        21,
    )
    d.save("base-datos")


def process(name, stages, detail):
    d = Diagram(284)
    for i, (icon, label, subtitle) in enumerate(stages):
        x = i * 282 + 3
        color, background = [(NAVY, BLUE), (TEAL, MINT), (GOLD, SAND), (NAVY, BLUE)][i]
        d.rect(x, 6, 246, 165, background, stroke=color)
        d.text(x+18, 38, f"0{i+1}", 20, color, True, "start")
        d.icon(icon, x+123, 51, color, 40)
        d.text(x+123, 106, label, 23, color, True)
        d.text(x+123, 140, subtitle, 20)
        if i < 3:
            d.edge(f"M{x+246} 89h33")
    d.edge("M550 173v29")
    d.rect(3, 205, 1092, 70, NAVY)
    d.text(549, 248, detail, 23, WHITE, True)
    d.save(name)


def timeline():
    d = Diagram(452)
    d.rect(0, 0, 1100, 48, NAVY, 8)
    d.text(20, 32, 'Actividad', 23, WHITE, True, 'start')
    for week in range(16):
        d.text(284+week*52, 32, str(week+1), 21, WHITE, True)
    stages = [('Definición',1,2),('Revisión',2,5),('Rastreo',5,8),('Procesamiento',8,10),
              ('Recomendación',10,12),('Consulta',11,13),('Evaluación',13,14),('Documentación',13,16)]
    for i,(label,start,end) in enumerate(stages):
        y = 52+i*49
        d.rect(0,y,1100,47, BLUE if i%2==0 else '#f7fafc', 4)
        d.text(18,y+32,label,23,INK,False,'start')
        for j in range(16):
            d.rect(258+j*52,y,2,47,WHITE,0)
        d.rect(262+(start-1)*52,y+10,(end-start+1)*52-7,27, TEAL if i in (2,3,4,5) else NAVY, 7)
    d.save('planificacion')


def supplementary():
    timeline()
    process('atributos', [('list','Muestrear','Resúmenes'),('chat','Proponer','Etiquetas'),
            ('check','Validar','Soporte y solape'),('document','Extraer','Campo e intervalo')],
            'Ejemplo de resultado   /   Presupuesto total   →   £5,000,000')
    process('evidencias', [('web','Seleccionar','Ficha y anexos'),('document','Localizar','Texto literal'),
            ('list','Ampliar','Contexto del bloque'),('check','Filtrar','Duplicados y ruido')],
            'Evidencia conservada   /   Texto, fuente y posición en el documento')
    process('cuestionario', [('document','Interpretar','Requisitos'),('chat','Preguntar','Un dato por vez'),
            ('check','Consolidar','Cobertura directa'),('list','Priorizar','Calidad y alcance')],
            'Hasta cinco preguntas iniciales y tres de seguimiento por ronda')


if __name__ == "__main__":
    supplementary()
    architecture()
    loop()
    navigation()
    extraction()
    consultation()
    recommendation()
    database()
