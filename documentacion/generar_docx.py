"""Genera archivos .docx a partir del texto de las entregas.

No usa librerías externas: arma el paquete OOXML mínimo con zipfile.
Los .docx resultantes se pueden importar directamente a Google Docs.
"""

from __future__ import annotations

import re
import zipfile
from html import escape
from pathlib import Path

BASE = Path(__file__).resolve().parent

TIPOS = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>"""

RELS = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>"""

DOC_RELS = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>"""

ESTILOS = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/><w:sz w:val="22"/></w:rPr></w:rPrDefault></w:docDefaults>
<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>
<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:pPr><w:spacing w:before="240" w:after="120"/></w:pPr><w:rPr><w:b/><w:sz w:val="36"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:pPr><w:spacing w:before="200" w:after="100"/></w:pPr><w:rPr><w:b/><w:sz w:val="30"/></w:rPr></w:style>
<w:style w:type="paragraph" w:styleId="Heading3"><w:name w:val="heading 3"/><w:pPr><w:spacing w:before="160" w:after="80"/></w:pPr><w:rPr><w:b/><w:sz w:val="26"/></w:rPr></w:style>
</w:styles>"""

SECCION = """<w:sectPr>
<w:pgSz w:w="11906" w:h="16838"/>
<w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134"/>
</w:sectPr>"""


def limpiar(texto: str) -> str:
    """Saca las marcas de markdown para que el Word quede prolijo."""
    texto = texto.replace("**", "").replace("`", "")
    texto = re.sub(r"\[(.*?)\]\((.*?)\)", r"\1", texto)
    return escape(texto)


def parrafo(texto: str, estilo: str | None = None) -> str:
    propiedades = ""
    if estilo:
        propiedades = f'<w:pPr><w:pStyle w:val="{estilo}"/></w:pPr>'
    return (
        f"<w:p>{propiedades}<w:r>"
        f'<w:t xml:space="preserve">{texto}</w:t></w:r></w:p>'
    )


def convertir(markdown: str) -> str:
    cuerpo: list[str] = []
    for linea_cruda in markdown.splitlines():
        linea = linea_cruda.rstrip()
        if not linea.strip():
            continue
        if linea.startswith("# "):
            cuerpo.append(parrafo(limpiar(linea[2:]), "Heading1"))
        elif linea.startswith("## "):
            cuerpo.append(parrafo(limpiar(linea[3:]), "Heading2"))
        elif linea.startswith("### "):
            cuerpo.append(parrafo(limpiar(linea[4:]), "Heading3"))
        elif linea.startswith("> "):
            cuerpo.append(parrafo("Nota: " + limpiar(linea[2:])))
        elif linea.startswith("- "):
            cuerpo.append(parrafo("•  " + limpiar(linea[2:])))
        elif re.match(r"^\s*\d+\.\s", linea):
            cuerpo.append(parrafo(limpiar(re.sub(r"^\s*(\d+)\.\s", r"\1.  ", linea))))
        else:
            cuerpo.append(parrafo(limpiar(linea)))
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        "<w:body>" + "".join(cuerpo) + SECCION + "</w:body></w:document>"
    )


def generar(entrada: Path, salida: Path) -> None:
    documento = convertir(entrada.read_text(encoding="utf-8"))
    with zipfile.ZipFile(salida, "w", zipfile.ZIP_DEFLATED) as archivo:
        archivo.writestr("[Content_Types].xml", TIPOS)
        archivo.writestr("_rels/.rels", RELS)
        archivo.writestr("word/_rels/document.xml.rels", DOC_RELS)
        archivo.writestr("word/styles.xml", ESTILOS)
        archivo.writestr("word/document.xml", documento)
    with zipfile.ZipFile(salida) as archivo:
        if archivo.testzip() is not None:
            raise RuntimeError(f"Archivo corrupto: {salida}")
    print(f"OK  {salida.name}")


if __name__ == "__main__":
    generar(
        BASE / "01_Propuesta_Para_GoogleDocs.md",
        BASE / "DiciembreFebrero - Santiago Villarroel - Retro Race - Propuesta.docx",
    )
    generar(
        BASE / "02_TrabajoRealizado_Para_GoogleDocs.md",
        BASE / "DiciembreFebrero - Santiago Villarroel - Retro Race - Trabajo Realizado.docx",
    )
