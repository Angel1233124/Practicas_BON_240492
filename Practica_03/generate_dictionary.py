"""Build the standalone Markdown dictionary from the Archify catalog JSON."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).parent
CATALOG = ROOT / ".archify" / "erd-respaldo-20261022" / "catalog.json"
MODEL = ROOT / ".archify" / "erd-respaldo-20261022" / "candidate.json"
OUTPUT = ROOT / "diccionario_datos.md"


def describe(table, column):
    name = column["name"].lower()
    if name == "id":
        return "Identificador único del registro."
    if name.endswith("_id"):
        return f"Referencia al registro relacionado ({name[:-3]})."
    if "status" in name:
        return "Estado operativo o indicador de vigencia del registro."
    if "date" in name or "time" in name:
        return "Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro."
    if any(word in name for word in ("price", "cost", "subtotal", "amount")):
        return "Importe monetario usado para calcular el precio, costo o total de la operación."
    if any(word in name for word in ("quantity", "stock")):
        return "Cantidad disponible o unidades asociadas a la operación."
    if "email" in name:
        return "Correo de contacto e identificación de la cuenta."
    if "password" in name:
        return "Credencial o material derivado para autenticar la cuenta."
    if any(word in name for word in ("name", "title")):
        return "Nombre legible usado para identificar el registro en la aplicación."
    if "description" in name:
        return "Texto descriptivo asociado al registro."
    if any(word in name for word in ("address", "postal", "city", "street")):
        return "Dato de localización usado para entrega y gestión de direcciones."
    if "operation" in name or "log" in table:
        return "Dato de auditoría que documenta la acción realizada y su resultado."
    return f"Atributo de negocio `{column['name']}` de `{table}`, usado para describir o gestionar el registro."


def md(value):
    return str(value).replace("|", r"\|").replace("\n", " ")


model = json.loads(MODEL.read_text(encoding="utf-8"))
catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
tables = catalog["tables"]
model_entities = {entity["label"].split(" · ", 1)[0]: entity for entity in model["entities"]}
if len(model_entities) != len(tables):
    raise ValueError("El modelo Archify y el catálogo no contienen el mismo número de tablas")
incoming = {table["name"]: [] for table in tables}
for table in tables:
    for fk in table["foreign_keys"]:
        incoming[fk["target"]].append(
            f"`{table['name']}` ({', '.join(fk['columns'])})"
        )

lines = [
    "# Diccionario de datos — `db_test_7b`", "",
    "## Alcance y procedencia", "",
    "Esquema derivado del catálogo Archify generado desde `Respaldos/respaldo 22-10.sql` (MySQL 8.0.36). Los conteos representan las tuplas INSERT del respaldo, no una consulta en vivo. Tipos, longitudes, nulabilidad, defaults y claves provienen del DDL; las descripciones de negocio se infieren de nombres y relaciones cuando no hay comentarios SQL.", "",
    "## Resumen", "",
    f"- Tablas: {len(tables)}; columnas: {sum(len(t['columns']) for t in tables)}; claves foráneas: {sum(len(t['foreign_keys']) for t in tables)}.", "",
]

for table in tables:
    table_name = table["name"]
    count = table["rows_in_dump"]
    active = table_name in {"tb_buyer_orders", "tb_carts", "tb_logs", "tbd_carts_items", "tbd_order_items", "tbd_user_payment_methods", "tb_user_addresses", "tbd_address_components", "tbd_products_users_providers", "tbd_users_wishlist_products"}
    frequency = "Escritura operativa con lecturas de seguimiento." if active else "Lectura alta; escrituras ocasionales de administración/catálogo."
    outgoing = []
    for fk in table["foreign_keys"]:
        outgoing.append(f"`{', '.join(fk['columns'])}` → `{fk['target']}` (`{', '.join(fk['target_columns'])}`)")
    lines += [
        f"## `{table_name}`", "", "### Metadatos de Rendimiento y Volumen", "",
        f"- Registros en el respaldo: **{count:,}** (tuplas INSERT).",
        f"- Frecuencia estimada: {frequency}",
        "- Relaciones explícitas (FK salientes): " + ("; ".join(outgoing) if outgoing else "Ninguna."),
        "- Linaje entrante: " + ("; ".join(incoming[table_name]) if incoming[table_name] else "Ninguna FK declarada."), "",
        "| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |",
        "|---|---|---|---|---|---|---|",
    ]
    for column in table["columns"]:
        data_type = column["type"].upper()
        match = re.search(r"\((.*)\)", data_type)
        precision = match.group(1) if match else "—"
        constraints = []
        if column["name"] in table["primary_key_columns"]:
            constraints.append("PK")
        if "fk" in column["key_roles"]:
            constraints.append("FK")
        if "uk" in column["key_roles"]:
            constraints.append("UNIQUE")
        constraints.append("NULL" if column["nullable"] else "NOT NULL")
        if column["default"] is not None:
            constraints.append("DEFAULT " + str(column["default"]))
        if column["auto_increment"]:
            constraints.append("AUTO_INCREMENT")
        enum_values = re.findall(r"'([^']*)'", data_type) if data_type.startswith("ENUM") else []
        allowed = "ENUM: " + ", ".join(enum_values) if enum_values else "—"
        if column["name"].lower() == "status" and data_type.startswith("BIT"):
            allowed = "b'0'=Inactivo; b'1'=Activo (convención inferida)"
        cells = [f"`{table_name}`", f"`{column['name']}`", f"`{data_type}`", f"`{precision}`" if precision != "—" else "—", "; ".join(constraints), describe(table_name, column), allowed]
        lines.append("| " + " | ".join(md(cell) for cell in cells) + " |")
    extra = [f"`{key['definition']}`" for key in table["keys"]]
    extra += [f"`{check}`" for check in table["checks"]]
    lines += ["", "**Índices y reglas adicionales:** " + ("; ".join(extra) if extra else "ninguno declarado") + ".", ""]

lines += [
    "## Notas de interpretación", "",
    "- Los ENUM enumeran exactamente las etiquetas textuales aceptadas por MySQL; no se inventan códigos numéricos.",
    "- Las frecuencias son estimaciones cualitativas por función de tabla. Los conteos describen el respaldo y pueden diferir del estado actual de una instancia.",
    "- Las claves e índices compuestos se conservan en las reglas adicionales; el linaje FK compuesto se lista como una relación por columna(s).",
]
OUTPUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"Generado {OUTPUT.name}: {len(tables)} tablas, {sum(len(t['columns']) for t in tables)} columnas")
