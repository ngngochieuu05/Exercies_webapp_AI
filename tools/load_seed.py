"""Nap supabase/seed_*.sql vao Supabase bang thong tin trong .env (khong can psql).

Chay tu thu muc goc repo:
    pip install "psycopg[binary]"
    python -I tools/load_seed.py
"""
import glob
import os
import re
import sys

import psycopg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read_env(path):
    env = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                k, v = line.split("=", 1)
                env[k.strip()] = v.strip()
    return env


def main():
    env = read_env(os.path.join(ROOT, ".env"))
    url = env["SUPABASE_DB_URL"]
    if "<" in url or "<" in env["SUPABASE_DB_USER"] or "<" in env["SUPABASE_DB_PASSWORD"]:
        sys.exit("Hay dien .env that (con ky tu <...>) truoc.")
    m = re.match(r"jdbc:postgresql://([^:/]+):(\d+)/([^?]+)", url)
    host, port, db = m.group(1), int(m.group(2)), m.group(3)

    files = sorted(glob.glob(os.path.join(ROOT, "supabase", "seed_*.sql")))
    with psycopg.connect(
        host=host, port=port, dbname=db,
        user=env["SUPABASE_DB_USER"], password=env["SUPABASE_DB_PASSWORD"],
        sslmode="require", autocommit=True,
    ) as conn:
        for p in files:
            print("Dang nap", os.path.basename(p), "...")
            with open(p, encoding="utf-8") as f:
                conn.execute(f.read())
        n = conn.execute("select count(*) from exercises").fetchone()[0]
        print("Tong so bai tap:", n, "(ky vong 1324)")


if __name__ == "__main__":
    main()
