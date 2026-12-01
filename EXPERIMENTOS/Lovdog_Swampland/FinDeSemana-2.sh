#!/bin/bash

echo "Nodo 2 — Plan mínimo indispensable (lotes 15–28)"
echo "sleep = floor(Espera * 1.5) minutos, solo entre lotes"
echo ""

# ============================================================
# FASE B — "ASO + IWO + último VCS" (lote 15, remanente)
# ============================================================

# Lote 15 — Espera 300 u → sleep 450m
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 20675
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261005 62057
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20260930 53093
echo "Esperando 450 minutos antes del siguiente lote"
sleep 450m

# ============================================================
# FASE C — "ACO + PSO + GA" (lotes 16–28)
# ============================================================

# Lote 16 — Espera 255 u → sleep floor(382.5) = 382m
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261103 10787
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 12574
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 18517
echo "Esperando 382 minutos antes del siguiente lote"
sleep 382m

# Lote 17 — Espera 249 u → sleep floor(373.5) = 373m
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261103 2156
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 10063
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 10688
echo "Esperando 373 minutos antes del siguiente lote"
sleep 373m

# Lote 18 — Espera 243 u → sleep floor(364.5) = 364m
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 4746
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 5941
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261103 24071
echo "Esperando 364 minutos antes del siguiente lote"
sleep 364m

# Lote 19 — Espera 174 u → sleep 261m
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 953
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261104 3305
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261027 7796
echo "Esperando 261 minutos antes del siguiente lote"
sleep 261m

# Lote 20 — Espera 174 u → sleep 261m
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 949
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 452
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 332
echo "Esperando 261 minutos antes del siguiente lote"
sleep 261m

# Lote 21 — Espera 174 u → sleep 261m
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 401
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 838
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 778
echo "Esperando 261 minutos antes del siguiente lote"
sleep 261m

# Lote 22 — Espera 174 u → sleep 261m
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 507
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261112 137
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261104 41818
echo "Esperando 261 minutos antes del siguiente lote"
sleep 261m

# Lote 23 — Espera 156 u → sleep 234m
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261028 758
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261028 883
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261101 926
echo "Esperando 234 minutos antes del siguiente lote"
sleep 234m

# Lote 24 — Espera 144 u → sleep 216m
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261027 6873
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261112 121
./RunLibre-RS.sh GA  -d=lvdsl_outputs/VacuaFound_20261112 21479
echo "Esperando 216 minutos antes del siguiente lote"
sleep 216m

# Lote 25 — Espera 86 u → sleep 129m
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 5658
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 60218
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 81778
echo "Esperando 129 minutos antes del siguiente lote"
sleep 129m

# Lote 26 — Espera 87 u → sleep floor(130.5) = 130m
# NOTA: GA_86946, GA_73902 y GA_91757 ya se lanzaron en los lotes 3–5 (Nodo 1).
# Separación ≥ 21 lotes → holgura amplia.
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 86946
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 73902
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 91757
echo "Esperando 130 minutos antes del siguiente lote"
sleep 130m

# Lote 27 — Espera 87 u → sleep floor(130.5) = 130m
# NOTA: GA_91757 repetido también aquí (lote 5 y lote 26); separación ≥ 21 lotes.
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 47697
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 96184
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261112 79569
echo "Esperando 130 minutos antes del siguiente lote"
sleep 130m

# Lote 28 — Espera 87 u → ÚLTIMO LOTE DEL NODO 2 (sin sleep final)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 48719
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 13028
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 37581

echo "Nodo 2 — todos los lotes han finalizado."

