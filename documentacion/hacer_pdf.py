"""Convierte la propuesta en PDF usando el Edge headless de Windows.

No necesita librerías externas: genera un HTML temporal y lo imprime a PDF.
"""

from __future__ import annotations

import html
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BASE = Path(__file__).resolve().parent
EDGE = Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")

CSS = """
body { font-family: 'Segoe UI', Calibri, sans-serif; font-size: 11pt;
       color: #16202c; max-width: 760px; margin: 35px auto; line-height: 1.45; }
h1 { font-size: 19pt; color: #0b3b66; border-bottom: 3px solid #00b8d4;
     padding-bottom: 8px; margin-bottom: 22px; }
h2 { font-size: 14pt; color: #0b3b66; margin-top: 26px; }
h3 { font-size: 12pt; color: #1d5f8a; margin-top: 18px; }
p { margin: 8px 0; }
ul { margin: 6px 0 6px 0; padding-left: 22px; }
li { margin: 4px 0; }
table { border-collapse: collapse; width: 100%; margin: 12px 0; font-size: 10pt; }
th, td { border: 1px solid #9aa8b5; padding: 6px 8px; text-align: left; }
th { background: #e8f4fa; }
.nota { color: #5a6875; font-size: 10pt; }
pre { background: #eef2f6; border-left: 3px solid #00b8d4; padding: 8px 12px;
      font-family: 'Courier New', monospace; font-size: 9.5pt; white-space: pre-wrap; }
code { font-family: 'Courier New', monospace; }
"""


def limpiar(texto: str) -> str:
    texto = texto.replace("**", "").replace("`", "")
    return html.escape(texto)


def convertir(markdown: str) -> str:
    lineas = markdown.splitlines()
    salida: list[str] = []
    i = 0
    while i < len(lineas):
        linea = lineas[i].rstrip()
        if not linea.strip():
            i += 1
            continue

        if linea.startswith("```"):
            bloque: list[str] = []
            i += 1
            while i < len(lineas) and not lineas[i].strip().startswith("```"):
                bloque.append(html.escape(lineas[i].rstrip()))
                i += 1
            i += 1
            salida.append("<pre>" + "\n".join(bloque) + "</pre>")
            continue

        if linea.startswith("|"):
            filas: list[list[str]] = []
            while i < len(lineas) and lineas[i].strip().startswith("|"):
                celdas = [c.strip() for c in lineas[i].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-{3,}:?", c) for c in celdas):
                    filas.append(celdas)
                i += 1
            cabecera, *cuerpo = filas
            salida.append("<table><thead><tr>" + "".join(f"<th>{limpiar(c)}</th>" for c in cabecera) + "</tr></thead><tbody>")
            for fila in cuerpo:
                salida.append("<tr>" + "".join(f"<td>{limpiar(c)}</td>" for c in fila) + "</tr>")
            salida.append("</tbody></table>")
            continue

        if linea.startswith("### "):
            salida.append(f"<h3>{limpiar(linea[4:])}</h3>")
        elif linea.startswith("## "):
            salida.append(f"<h2>{limpiar(linea[3:])}</h2>")
        elif linea.startswith("# "):
            salida.append(f"<h1>{limpiar(linea[2:])}</h1>")
        elif linea.startswith("- "):
            items: list[str] = []
            while i < len(lineas) and lineas[i].rstrip().startswith("- "):
                items.append(f"<li>{limpiar(lineas[i].rstrip()[2:])}</li>")
                i += 1
            salida.append("<ul>" + "".join(items) + "</ul>")
            continue
        elif linea.startswith("> "):
            salida.append(f'<p class="nota">Nota: {limpiar(linea[2:])}</p>')
        else:
            salida.append(f"<p>{limpiar(linea)}</p>")
        i += 1

    return ("<!DOCTYPE html><html><head><meta charset='utf-8'><style>" + CSS +
            "</style></head><body>" + "".join(salida) + "</body></html>")


def main() -> None:
    entrada = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else BASE / "01_Propuesta_Para_GoogleDocs.md"
    )
    nombre = (
        Path(sys.argv[2]).name
        if len(sys.argv) > 2
        else "DiciembreFebrero - Santiago Villarroel - Retro Race - Propuesta.pdf"
    )
    markdown = entrada.read_text(encoding="utf-8")
    pdf = BASE / nombre

    with tempfile.TemporaryDirectory(prefix="propuesta-pdf-") as temporal:
        temporal_path = Path(temporal)
        html_file = temporal_path / "propuesta.html"
        html_file.write_text(convertir(markdown), encoding="utf-8")
        perfil = temporal_path / "perfil-edge"
        comando = [
            str(EDGE),
            "--headless=new",
            "--disable-gpu",
            "--no-pdf-header-footer",
            f"--user-data-dir={perfil}",
            f"--print-to-pdf={pdf}",
            html_file.as_uri(),
        ]
        resultado = subprocess.run(
            comando, capture_output=True, text=True, timeout=120, check=False
        )
        if resultado.stderr.strip():
            print(resultado.stderr.strip()[-500:])

    if not pdf.exists() or pdf.stat().st_size < 1000:
        raise RuntimeError("No se pudo generar el PDF")
    print(f"OK  {pdf.name}  ({pdf.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
