#!/usr/bin/env python3
"""Gera datasets de exemplo (clientes e vendas) em ./data para o curso."""
import csv
import os
import random
from datetime import date, timedelta

random.seed(42)
DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")
os.makedirs(DATA_DIR, exist_ok=True)

CIDADES = ["São Paulo", "Rio de Janeiro", "Belo Horizonte", "Curitiba", "Recife", "Porto Alegre"]
PRODUTOS = [
    ("Notebook", 4200.0), ("Mouse", 90.0), ("Teclado", 180.0),
    ("Monitor", 1100.0), ("Headset", 320.0), ("Webcam", 250.0),
]

N_CLIENTES = 200
N_VENDAS = 5000

# ---- clientes.csv ----------------------------------------------------------
with open(os.path.join(DATA_DIR, "clientes.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["cliente_id", "nome", "cidade", "segmento"])
    for i in range(1, N_CLIENTES + 1):
        w.writerow([i, f"Cliente {i:03d}", random.choice(CIDADES),
                    random.choice(["varejo", "corporativo"])])

# ---- vendas.csv ------------------------------------------------------------
start = date(2024, 1, 1)
with open(os.path.join(DATA_DIR, "vendas.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["venda_id", "cliente_id", "produto", "quantidade", "preco_unitario", "data"])
    for i in range(1, N_VENDAS + 1):
        produto, preco = random.choice(PRODUTOS)
        qtd = random.randint(1, 5)
        dia = start + timedelta(days=random.randint(0, 364))
        w.writerow([i, random.randint(1, N_CLIENTES), produto, qtd, preco, dia.isoformat()])

print(f">> Gerados clientes.csv ({N_CLIENTES}) e vendas.csv ({N_VENDAS}) em {DATA_DIR}")
