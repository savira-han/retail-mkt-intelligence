from pathlib import Path
import re
import duckdb

# --------------------------------------------------
# 1. Project path parameter
# --------------------------------------------------

# Project root = one level above this script
PROJECT_ROOT = Path(__file__).resolve().parents[1]

DB_PATH = PROJECT_ROOT / "retailmkt.db"
CSV_DIR = PROJECT_ROOT / "data" / "datamart_csv"
SCHEMA_NAME = "datamart"

print(f"Project root: {PROJECT_ROOT}")
print(f"Database: {DB_PATH}")
print(f"CSV directory: {CSV_DIR}")
print(f"Target schema: {SCHEMA_NAME}")

# --------------------------------------------------
# 2. Check path
# --------------------------------------------------

if not CSV_DIR.exists() or not CSV_DIR.is_dir():
    raise FileNotFoundError(
        f"CSV directory not found: {CSV_DIR}"
    )

csv_files = sorted(CSV_DIR.glob("*.csv"))

if not csv_files:
    raise FileNotFoundError(
        f"No CSV files found in: {CSV_DIR}"
    )

DB_PATH.parent.mkdir(parents=True, exist_ok=True)

# --------------------------------------------------
# 3. Connect to DuckDB
# --------------------------------------------------

con = duckdb.connect(str(DB_PATH))

try:
    safe_schema = SCHEMA_NAME.replace('"', '""')
    con.execute(f'CREATE SCHEMA IF NOT EXISTS "{safe_schema}";')

    print(f"\nFound {len(csv_files)} CSV files.")
    print("\nStarting CSV ingestion...\n")

    # --------------------------------------------------
    # 4. Ingest each CSV into the datamart schema
    # --------------------------------------------------

    for csv_file in csv_files:
        raw_name = csv_file.stem.strip().lower()
        clean_name = re.sub(r"[^a-z0-9_]+", "_", raw_name)
        table_name = re.sub(r"_+", "_", clean_name).strip("_")

        safe_table_name = table_name.replace('"', '""')
        safe_csv_path = str(csv_file.resolve()).replace("'", "''")

        con.execute("BEGIN TRANSACTION;")
        try:
            con.execute(f"""
                CREATE OR REPLACE TABLE "{safe_schema}"."{safe_table_name}" AS
                SELECT *
                FROM read_csv_auto(
                    '{safe_csv_path}',
                    header = TRUE,
                    sample_size = -1
                );
            """)
            con.execute("COMMIT;")
        except Exception:
            con.execute("ROLLBACK;")
            raise

        row_count = con.execute(f"""
            SELECT COUNT(*)
            FROM "{safe_schema}"."{safe_table_name}";
        """).fetchone()[0]

        print(f"Loaded: {SCHEMA_NAME}.{table_name} <- {csv_file.name} ({row_count:,} rows)")

    print("\nCSV ingestion completed successfully.")

finally:
    con.close()