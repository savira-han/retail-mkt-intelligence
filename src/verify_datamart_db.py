from pathlib import Path
import duckdb

# --------------------------------------------------
# 1. Define project paths
# --------------------------------------------------

# Project root = one level above this script
PROJECT_ROOT = Path(__file__).resolve().parents[1]

DB_PATH = PROJECT_ROOT / "retailmkt.db"
SCHEMA_NAME = "datamart"

print(f"Project root: {PROJECT_ROOT}")
print(f"Database: {DB_PATH}")
print(f"Target schema: {SCHEMA_NAME}")

# --------------------------------------------------
# 2. Validate database path
# --------------------------------------------------

if not DB_PATH.exists():
    raise FileNotFoundError(
        f"Database not found: {DB_PATH}"
    )

# --------------------------------------------------
# 3. Connect to DuckDB (read-only)
# --------------------------------------------------

con = duckdb.connect(str(DB_PATH), read_only=True)

try:
    tables = con.execute("""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = ?
          AND table_type = 'BASE TABLE'
        ORDER BY table_name
    """, [SCHEMA_NAME]).fetchall()

    if not tables:
        print(f"\nNo tables found in schema '{SCHEMA_NAME}'.")
    else:
        print(f"\nFound {len(tables)} tables in '{SCHEMA_NAME}'.\n")

        # --------------------------------------------------
        # 4. Print table summary and column types
        # --------------------------------------------------

        safe_schema = SCHEMA_NAME.replace('"', '""')

        for (table_name,) in tables:
            safe_table = table_name.replace('"', '""')
            qualified_name = f'"{safe_schema}"."{safe_table}"'

            row_count = con.execute(
                f"SELECT COUNT(*) FROM {qualified_name};"
            ).fetchone()[0]

            columns = con.execute(
                f"DESCRIBE {qualified_name};"
            ).fetchall()

            print(f"Table: {SCHEMA_NAME}.{table_name}")
            print(f"Total rows: {row_count:,} | Total columns: {len(columns)}")
            for col_name, col_type, *_ in columns:
                print(f"  - {col_name}: {col_type}")
            print()

        print("Verification completed successfully.")

finally:
    con.close()