#!/bin/bash

echo "Fin de semana ocupado uwu"
echo ""

#./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261030 321
#./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 5766
#./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 12043

#echo "Esperando 12 horas para iniciar"
#sleep 12h

# Par 1 (GA + PSO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 41818
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261101 926
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 2 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 5658
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261027 7796
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261027 6873
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 3 (GA + PSO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 60218
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261028 758
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 4 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 48719
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 65131
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 5 (GA + PSO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20260728 74
./RunLibre-RS.sh PSO -d=lvdsl_outputs/VacuaFound_20261028 883
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 6 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 81778
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 50699
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 7 (VCS + ACO)
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 3312
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261103 24071
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 8 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 13028
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 42041
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 9 (IWO + VCS)
./RunLibre-RS.sh IWO -d=lvdsl_outputs/VacuaFound_20260728 1538
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 13594
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 10 (GA + ACO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 37581
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261106 3305
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 11 (ASO + VCS)
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 51520
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 2876
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 12 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20261104 84656
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 39031
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 13 (VCS + ACO)
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20260728 13511
./RunLibre-RS.sh ACO -d=lvdsl_outputs/VacuaFound_20261103 157
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 14 (ASO + VCS)
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261006 67570
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 572
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 15 (GA + ASO)
./RunLibre-RS.sh GA -d=lvdsl_outputs/VacuaFound_20260728 492
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20260930 71334
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 16 (ASO + VCS)
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261103 3560
./RunLibre-RS.sh VCS -d=lvdsl_outputs/VacuaFound_20261103 2897
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 17 (ASO + ACO)
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261030 20675
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261027 5891
echo "Esperando 12 horas antes del siguiente lote"
sleep 12h

# Par 18 (ASO + ASO - remanente inevitable)
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20260930 53093
./RunLibre-RS.sh ASO -d=lvdsl_outputs/VacuaFound_20261005 62057
echo "Todos los lotes han finalizado."

