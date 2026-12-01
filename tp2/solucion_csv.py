"""
Convierte la solución de SCIP (.sol) en CSVs de producción por producto y mes.
Uso:  python3 solucion_csv.py modelo_ej4.sol
Genera: produccion_propia.csv, produccion_tercerizada.csv, produccion_total.csv,
        stock.csv  (mismo formato que la demanda: Mes + Producto A..E)
"""
import re, sys, csv, os

archivo = sys.argv[1]
productos = "ABCDE"
meses = [f"{m}/{a}" for a in (27, 28) for m in
         ["Ene","Feb","Mar","Abr","May","Jun","Jul","Ago","Sep","Oct","Nov","Dic"]]

# vals[var][(producto, mes)] ; las variables en 0 no aparecen en el .sol
vals = {v: {} for v in "xzs"}
pat = re.compile(r"^([xzs])\W([A-E])\W(\d+)\s+([-+0-9.eE]+)", re.IGNORECASE)
with open(archivo) as f:
    for linea in f:
        m = pat.match(linea.strip())
        if m:
            v, p, t, val = m.groups()
            v, p = v.lower(), p.upper()
            vals[v][(p, int(t))] = round(float(val))

if not any(vals.values()):
    print("ATENCIÓN: no se leyó ninguna variable. Primeras líneas del archivo:")
    with open(archivo) as f:
        print("".join(f.readlines()[:8]))
    sys.exit(1)
print({k: len(v) for k, v in vals.items()}, "variables no nulas leídas")

def escribir(nombre, get):
    carpeta = os.path.join(os.path.splitext(archivo)[0].split("/")[0], "resultados")
    ruta_salida = os.path.join(carpeta, nombre)
    os.makedirs(carpeta, exist_ok=True)
    with open(ruta_salida, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["Mes"] + [f"Producto {p}" for p in productos])
        for t in range(1, 25):
            w.writerow([meses[t-1]] + [get(p, t) for p in productos])
        f.close()

escribir("produccion_propia.csv",       lambda p, t: vals["x"].get((p, t), 0))
escribir("produccion_tercerizada.csv",  lambda p, t: vals["z"].get((p, t), 0))
escribir("produccion_total.csv",        lambda p, t: vals["x"].get((p, t), 0) + vals["z"].get((p, t), 0))
escribir("stock.csv",                   lambda p, t: vals["s"].get((p, t), 0))
print("Listo: produccion_propia.csv, produccion_tercerizada.csv, produccion_total.csv, stock.csv")
