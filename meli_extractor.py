"""
=============================================================
  MERCADO LIBRE ARGENTINA — ANÁLISIS DE PRODUCTOS
  Descripción: Carga, transforma y analiza datos de productos
               desde un archivo CSV local.
=============================================================
"""

import pandas as pd
import logging
import os

# ─────────────────────────────────────────────
# CONFIGURACIÓN — solo cambiá esta línea
# ─────────────────────────────────────────────

INPUT_FILE = "data/meli_marketplace_completo_2026.csv"  # Cambiá por el CSV que querés analizar
OUTPUT_DIR = "data"
LOG_LEVEL  = logging.INFO

# ─────────────────────────────────────────────
# LOGGING
# ─────────────────────────────────────────────

logging.basicConfig(
    level=LOG_LEVEL,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler("pipeline.log", encoding="utf-8")
    ]
)
logger = logging.getLogger(__name__)


# ─────────────────────────────────────────────
# 1. CARGA DE DATOS
# ─────────────────────────────────────────────

def load_data(filepath: str) -> pd.DataFrame:
    logger.info(f"Cargando datos desde: {filepath}")
    if not os.path.exists(filepath):
        logger.error(f"No se encontró el archivo: {filepath}")
        return pd.DataFrame()
    df = pd.read_csv(filepath, encoding="utf-8-sig")
    logger.info(f"Datos cargados. Shape: {df.shape}")
    return df


# ─────────────────────────────────────────────
# 2. LIMPIEZA
# ─────────────────────────────────────────────

def clean_dataframe(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Limpiando DataFrame...")
    df = df.drop_duplicates(subset="item_id").reset_index(drop=True)

    numeric_cols = ["price", "original_price", "available_quantity", "sold_quantity"]
    for col in numeric_cols:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors="coerce")

    text_cols = ["title", "brand", "model", "condition", "city", "state"]
    for col in text_cols:
        if col in df.columns:
            df[col] = df[col].astype(str).str.strip().str.lower()
            df[col] = df[col].replace("none", pd.NA)

    logger.info(f"Filas después de limpieza: {len(df)}")
    return df


# ─────────────────────────────────────────────
# 3. EXPORTAR SUMMARY
# ─────────────────────────────────────────────

def export_summary(df: pd.DataFrame) -> None:
    # Agrupar por categoría si existe, sino por marca
    group_col = "category" if "category" in df.columns else "brand"

    summary = df.groupby(group_col).agg(
        publicaciones  = ("item_id", "count"),
        precio_promedio= ("price", "mean"),
        precio_minimo  = ("price", "min"),
        precio_maximo  = ("price", "max"),
        ventas_totales = ("sold_quantity", "sum"),
        envio_gratis   = ("free_shipping", "sum"),
    ).round(0).sort_values("ventas_totales", ascending=False).reset_index()

    os.makedirs(OUTPUT_DIR, exist_ok=True)
    filepath = os.path.join(OUTPUT_DIR, "summary.csv")
    summary.to_csv(filepath, index=False, encoding="utf-8-sig")
    logger.info(f"Summary exportado: {filepath}")


# ─────────────────────────────────────────────
# 4. EDA
# ─────────────────────────────────────────────

def print_eda(df: pd.DataFrame) -> None:
    print("\n" + "="*60)
    print("  EDA — RESUMEN DEL DATASET")
    print("="*60)
    print(f"  Total productos:    {len(df):,}")
    print(f"  Precio promedio:    ${df['price'].mean():,.0f} ARS")
    print(f"  Precio mediano:     ${df['price'].median():,.0f} ARS")
    print(f"  Con envío gratis:   {df['free_shipping'].sum():,} ({df['free_shipping'].mean()*100:.1f}%)")

    if "category" in df.columns:
        print("\n  VENTAS POR CATEGORÍA (top 10):")
        print(df.groupby("category")["sold_quantity"].sum().sort_values(ascending=False).head(10).to_string())

        print("\n  PRECIO PROMEDIO POR CATEGORÍA:")
        print(df.groupby("category")["price"].mean().sort_values(ascending=False).round(0).to_string())
    else:
        print("\n  TOP 5 MARCAS POR VENTAS:")
        print(df.groupby("brand")["sold_quantity"].sum().sort_values(ascending=False).head(5).to_string())

    print("\n  TOP 5 PROVINCIAS:")
    print(df["state"].value_counts().head(5).to_string())
    print("="*60 + "\n")


# ─────────────────────────────────────────────
# PIPELINE PRINCIPAL
# ─────────────────────────────────────────────

def run_pipeline(filepath: str = INPUT_FILE) -> pd.DataFrame:
    logger.info("=" * 50)
    logger.info(f"PIPELINE INICIADO — {filepath}")
    logger.info("=" * 50)

    df = load_data(filepath)
    if df.empty:
        return pd.DataFrame()

    df = clean_dataframe(df)
    export_summary(df)
    print_eda(df)

    logger.info("PIPELINE FINALIZADO ✓")
    return df


if __name__ == "__main__":
    df = run_pipeline(filepath=INPUT_FILE)