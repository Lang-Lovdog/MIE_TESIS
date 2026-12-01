#!/bin/bash

echo "Nodo 1 — Plan mínimo indispensable (lotes 1–14)"
echo "sleep = floor(Espera * 1.5) minutos, solo entre lotes"
echo ""

# ============================================================
# FASE A — "Base-building bajo el techo de VCS" (lotes 1–6)
# ============================================================

# Lote 1 — Espera 522 u → sleep 783m
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 12692
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 10738
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 5720
echo "Esperando 783 minutos antes del siguiente lote"
sleep 783m

# Lote 2 — Espera 522 u → sleep 783m
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 11211
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 12114
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 53371
echo "Esperando 783 minutos antes del siguiente lote"
sleep 783m

# Lote 3 — Espera 516 u → sleep 774m
# NOTA: GA_86946 se repite en el lote 26 del plan (Nodo 2). Distancia ≥ 20 lotes.
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 4471
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261027 13983
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261112 86946
echo "Esperando 774 minutos antes del siguiente lote"
sleep 774m

# Lote 4 — Espera 504 u → sleep 756m
# NOTA: GA_73902 se repite en el lote 26 del plan (Nodo 2).
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 1729
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261104 1427
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261112 73902
echo "Esperando 756 minutos antes del siguiente lote"
sleep 756m

# Lote 5 — Espera 498 u → sleep 747m
# NOTA: GA_91757 se repite en los lotes 26 y 27 del plan (Nodo 2).
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261027 12753
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 572
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261112 91757
echo "Esperando 747 minutos antes del siguiente lote"
sleep 747m

# Lote 6 — Espera 480 u → sleep 720m
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 2876
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 2897
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 935
echo "Esperando 720 minutos antes del siguiente lote"
sleep 720m

# ============================================================
# FASE B — "ASO + IWO + último VCS" (lotes 7–14 en este nodo)
# ============================================================

# Lote 7 — Espera 410 u → sleep 615m
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261104 13832
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 42041
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 50699
echo "Esperando 615 minutos antes del siguiente lote"
sleep 615m

# Lote 8 — Espera 400 u → sleep 600m
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 51520
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 39031
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261006 67570
echo "Esperando 600 minutos antes del siguiente lote"
sleep 600m

# Lote 9 — Espera 380 u → sleep 570m
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 65131
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20260930 71334
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 52816
echo "Esperando 570 minutos antes del siguiente lote"
sleep 570m

# Lote 10 — Espera 348 u → sleep 522m
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 76033
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 76671
# VCS_12043: directorio 20261103 (elegido por el usuario).
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 12043
echo "Esperando 522 minutos antes del siguiente lote"
sleep 522m

# Lote 11 — Espera 348 u → sleep 522m
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 42951
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 911
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 14430
echo "Esperando 522 minutos antes del siguiente lote"
sleep 522m

# Lote 12 — Espera 348 u → sleep 522m
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 38696
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 4814
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 85460
echo "Esperando 522 minutos antes del siguiente lote"
sleep 522m

# Lote 13 — Espera 348 u → sleep 522m
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 14297
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 152365
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 76627
echo "Esperando 522 minutos antes del siguiente lote"
sleep 522m

# Lote 14 — Espera 348 u → ÚLTIMO LOTE DEL NODO 1 (sin sleep final)
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 52380
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20261112 37909
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261103 3560

echo "Nodo 1 — todos los lotes han finalizado."

