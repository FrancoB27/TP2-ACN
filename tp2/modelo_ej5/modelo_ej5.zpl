# TP2 - Planificación de la producción (Ejercicio 5)
# Capacidad mínima del depósito que hace factible el problema
# (sobre el modelo del Ejercicio 4)
# Resolver desde SCIP con:
# 	read "<PATH/modelo_ej5.zpl>"
#	optimize
#	display statistics
#	write solution "<PATH/modelo_ej5.sol>"
# Requiere demanda.csv (producto,mes,demanda) en la misma carpeta
# Grupo: Arechaga, Bergman, Gonzalez Merlhe, Doeswijk

# ---------- Conjuntos ----------
set I  := { "A", "B", "C", "D", "E" };
set T  := { 1 .. 24 };
set T0 := { 0 .. 24 };

# ---------- Parámetros ----------
param d[I * T] := read "../demanda.csv" as "<1s,2n> 3n" skip 1;

param c      := 370;   # costo unitario de producción propia
param a      := 540;   # costo unitario de tercerización
param capX   := 120;   # capacidad máxima por producto y mes
param capTot := 300;   # límite de producción propia total mensual
param capTer := 200;   # límite de tercerización total mensual
param minTer := 20;    # lote mínimo de tercerización
param lote   := 10;    # tamaño de lote de producción propia

# ---------- Variables ----------
var x[I * T]  >= 0 <= capX;          # unidades fabricadas
var y[I * T]  integer >= 0 <= 12;    # lotes de 10 unidades
var s[I * T0] >= 0;                  # stock al final del mes
var z[I * T]  >= 0;                  # unidades tercerizadas
var w[I * T]  binary;                # 1 si se terceriza i en t
var K         >= 0;                  # capacidad del depósito (NUEVA: ahora es variable)

# ---------- Función objetivo ----------
# Se minimiza la capacidad del depósito en lugar del costo
minimize capacidad: K;

# ---------- Restricciones ----------
# (7) Stock inicial nulo
subto stock_inicial:
    forall <i> in I : s[i,0] == 0;

# (1) Balance de inventario
subto balance:
    forall <i,t> in I * T :
        s[i,t] == s[i,t-1] + x[i,t] + z[i,t] - d[i,t];

# (2) Producción en lotes de 10
subto lotes:
    forall <i,t> in I * T : x[i,t] == lote * y[i,t];

# (5) Capacidad del depósito: ahora acotada por la variable K
subto deposito:
    forall <t> in T : sum <i> in I : s[i,t] <= K;

# (8) Límite de producción propia mensual
subto limite_prod:
    forall <t> in T : sum <i> in I : x[i,t] <= capTot;

# (9) Límite de tercerización mensual
subto limite_terc:
    forall <t> in T : sum <i> in I : z[i,t] <= capTer;

# (12) Lote mínimo de tercerización (20 w <= z <= 200 w)
subto terc_min:
    forall <i,t> in I * T : z[i,t] >= minTer * w[i,t];
subto terc_max:
    forall <i,t> in I * T : z[i,t] <= capTer * w[i,t];
