"""Importa as 120 transações do XLSX sem avaliar instruções ou fórmulas das células."""

from collections import Counter
from decimal import Decimal
from hashlib import sha256
import json
from pathlib import Path
import sys
from xml.etree import ElementTree as ET
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "data/sources/AUREON_Tabela_120_Transacoes.xlsx"
DEST = ROOT / "data/transactions.json"
ROLES = {
    "Ferreiro": "smith",
    "Fazendeiro": "farmer",
    "Alfaiate": "tailor",
    "Carpinteiro": "carpenter",
}
NS = {"s": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}


def read_sheet(archive, name):
    shared = []
    if "xl/sharedStrings.xml" in archive.namelist():
        shared = [
            "".join(x.itertext())
            for x in ET.fromstring(archive.read("xl/sharedStrings.xml")).findall("s:si", NS)
        ]
    rows = []
    for row in ET.fromstring(archive.read(name)).findall("s:sheetData/s:row", NS):
        values = {}
        for cell in row.findall("s:c", NS):
            if cell.find("s:f", NS) is not None:
                raise ValueError("Fórmulas exigem exportação de valores antes de importar")
            value = cell.find("s:v", NS)
            text = value.text if value is not None else ""
            if cell.get("t") == "s":
                text = shared[int(text)]
            elif cell.get("t") == "inlineStr":
                text = "".join(cell.find("s:is", NS).itertext())
            values["".join(c for c in cell.get("r") if c.isalpha())] = text
        rows.append((int(row.get("r")), values))
    return rows


def units(value):
    scaled = Decimal(value) * 100
    if scaled != scaled.to_integral_value():
        raise ValueError(f"Precisão superior a centésimos: {value}")
    return int(scaled)


def convert(path=SOURCE):
    events = []
    products = {}
    with ZipFile(path) as archive:
        for row, cells in read_sheet(archive, "xl/worksheets/sheet1.xml")[1:]:
            buyer, seller = ROLES[cells["B"]], ROLES[cells["C"]]
            if cells["A"] != cells["B"] or buyer == seller:
                raise ValueError(f"Campanha inconsistente na linha {row}")
            price, wellbeing, resources = (units(cells[key]) for key in ["F", "G", "H"])
            if resources * 2 != wellbeing * 3:
                raise ValueError(f"Conversão 1,5 incorreta na linha {row}")
            title = cells["E"]
            values = price, wellbeing, resources
            if title in products and products[title] != values:
                raise ValueError(f"Produto igual com valores distintos: {title}")
            products[title] = values
            ordinal = int(cells["D"])
            events.append(
                {
                    "id": f"{buyer}-{seller}-{ordinal:02d}",
                    "buyer": buyer,
                    "seller": seller,
                    "ordinal": ordinal,
                    "product": title,
                    "price_minor": price,
                    "wellbeing_units": wellbeing,
                    "resource_cost_units": resources,
                    "source_row": row,
                    "narrative": f"O {cells['B'].lower()} precisa de {title.lower()} para sua rotina. O {cells['C'].lower()} pode atender essa necessidade.",
                }
            )
        # Confere também a aba de conversão, não apenas a tabela principal.
        for row, cells in read_sheet(archive, "xl/worksheets/sheet3.xml")[1:]:
            if units(cells["B"]) * 2 != units(cells["A"]) * 3:
                raise ValueError(f"Conversão auxiliar inválida na linha {row}")
    counts = Counter((e["buyer"], e["seller"]) for e in events)
    assert len(events) == 120 and len({e["id"] for e in events}) == 120
    assert len(counts) == 12 and set(counts.values()) == {10}
    assert Counter(e["buyer"] for e in events) == Counter(dict.fromkeys(ROLES.values(), 30))
    return {
        "catalog_version": 1,
        "source": path.name,
        "source_sha256": sha256(path.read_bytes()).hexdigest(),
        "events": events,
    }


def main():
    catalog = convert()
    rendered = json.dumps(catalog, ensure_ascii=False, indent=2) + "\n"
    if "--check" in sys.argv:
        if not DEST.exists() or DEST.read_text() != rendered:
            raise SystemExit(
                "Catálogo diverge do XLSX. Execute python3 tools/import_transactions.py"
            )
        print("XLSX: 120 linhas, 4×30 eventos, 12×10 pares, produtos e frações: OK")
    else:
        DEST.write_text(rendered)
        print(f"120 eventos importados para {DEST.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
