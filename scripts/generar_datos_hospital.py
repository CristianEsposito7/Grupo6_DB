"""Genera un seed T-SQL reproducible para el esquema Hospital, sin conectarse a SQL Server."""
from __future__ import annotations

import argparse
import base64
import random
from collections import Counter, defaultdict
from datetime import date, datetime, time, timedelta
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
TABLAS = (
    "PERSONA", "PACIENTE", "MEDICO", "SECTOR", "HABITACION", "CAMA",
    "INTERNACION", "ASIGNADO_A", "ESPECIALIDAD", "SE_ESPECIALIZA",
    "PERIODO_DE_VACACIONES", "TURNO", "HACE_GUARDIA_EN", "RONDA",
    "ES_PUNTO_DE_CONTROL_DE", "RECORRIDO", "COMENTARIO", "REGISTRA",
)
IDENTIDADES = {
    "SECTOR": "id_sector", "INTERNACION": "id_int", "ESPECIALIDAD": "id_especialidad",
    "PERIODO_DE_VACACIONES": "nro_vacacion", "TURNO": "id_turno", "RONDA": "cod_ronda",
    "RECORRIDO": "id_recorrido", "COMENTARIO": "id_coment",
}
REFERENCIAS = {
    ("HABITACION", "id_sector"): "SECTOR",
    ("ASIGNADO_A", "id_int"): "INTERNACION",
    ("SE_ESPECIALIZA", "id_especialidad"): "ESPECIALIDAD",
    ("HACE_GUARDIA_EN", "id_especialidad"): "ESPECIALIDAD",
    ("HACE_GUARDIA_EN", "id_turno"): "TURNO",
    ("RONDA", "id_turno"): "TURNO",
    ("ES_PUNTO_DE_CONTROL_DE", "cod_ronda"): "RONDA",
    ("RECORRIDO", "cod_ronda"): "RONDA",
    ("RECORRIDO", "id_especialidad"): "ESPECIALIDAD",
    ("REGISTRA", "id_int"): "INTERNACION",
    ("REGISTRA", "id_coment"): "COMENTARIO",
    ("REGISTRA", "id_recorrido"): "RECORRIDO",
}
CLAVES = {
    "PERSONA": ("tipo_doc", "nro_doc"), "PACIENTE": ("tipo_doc", "nro_doc"),
    "MEDICO": ("matricula",), "SECTOR": ("id_sector",), "HABITACION": ("nro_habitacion",),
    "CAMA": ("nro_habitacion", "nro_cama"), "INTERNACION": ("id_int",),
    "ASIGNADO_A": ("id_int", "fecha_asignacion", "hora_asignacion"),
    "ESPECIALIDAD": ("id_especialidad",), "SE_ESPECIALIZA": ("matricula", "id_especialidad"),
    "PERIODO_DE_VACACIONES": ("matricula", "nro_vacacion"), "TURNO": ("id_turno",),
    "HACE_GUARDIA_EN": ("matricula", "id_turno", "id_especialidad"), "RONDA": ("cod_ronda",),
    "ES_PUNTO_DE_CONTROL_DE": ("cod_ronda", "nro_habitacion"), "RECORRIDO": ("id_recorrido",),
    "COMENTARIO": ("id_coment",), "REGISTRA": ("id_int", "id_coment"),
}
ORDEN = (
    "PERSONA", "PACIENTE", "MEDICO", "SECTOR", "HABITACION", "CAMA", "INTERNACION",
    "ASIGNADO_A", "ESPECIALIDAD", "SE_ESPECIALIZA", "PERIODO_DE_VACACIONES", "TURNO",
    "HACE_GUARDIA_EN", "RONDA", "ES_PUNTO_DE_CONTROL_DE", "RECORRIDO", "COMENTARIO", "REGISTRA",
)


def diccionario(archivo: Path) -> list[str]:
    valores = []
    for linea in archivo.read_text(encoding="utf-8-sig").splitlines():
        valor = linea.strip()
        if valor and len(valor) <= 20 and valor not in valores:
            # Las columnas actuales son VARCHAR(20). El seed requiere una colación
            # compatible con los caracteres españoles (o VARCHAR UTF-8).
            valor.encode("cp1252")
            valores.append(valor)
    if not valores:
        raise ValueError(f"Diccionario vacío o sin valores de hasta 20 caracteres: {archivo}")
    return valores


def cuil(documento: int) -> str:
    for prefijo in (20, 27, 23):
        cuerpo = f"{prefijo}{documento:08d}"
        resto = sum(int(d) * p for d, p in zip(cuerpo, (5, 4, 3, 2, 7, 6, 5, 4, 3, 2))) % 11
        digito = (11 - resto) % 11
        if digito < 10:
            return f"{prefijo}-{documento:08d}-{digito}"
    raise ValueError("No se pudo calcular un CUIL sintético")


def generar(fecha: date, semilla: int = 6, nombres: Path | None = None, apellidos: Path | None = None):
    rng = random.Random(semilla)
    nombres_validos = diccionario(nombres or RAIZ / "docs/nombres-propios-ar.txt")
    apellidos_validos = diccionario(apellidos or RAIZ / "docs/apellidos-es.txt")
    fin_mes = fecha.replace(day=1) - timedelta(days=1)
    inicio_mes = fin_mes.replace(day=1)
    datos = {tabla: [] for tabla in TABLAS}

    def agregar(tabla, **fila):
        datos[tabla].append(fila)

    # 18 médicos + 14 personas adicionales. El médico 0 también es paciente,
    # sin duplicarlo en PERSONA. Los documentos son exclusivamente sintéticos.
    for i in range(32):
        agregar("PERSONA", tipo_doc="DNI", nro_doc=90_000_000 + i,
                apellido=rng.choice(apellidos_validos), nombre_persona=rng.choice(nombres_validos),
                es_paciente=(i == 0 or i >= 18),activo = True)
    foto = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=")
    for i in range(18):
        agregar("MEDICO", matricula=1000 + i, cuil_cuit=cuil(90_000_000 + i), foto=foto,
                max_guardias=16, fecha_de_ingreso=inicio_mes - timedelta(days=3650), tipo_doc="DNI", nro_doc=90_000_000 + i)
    for i, documento in enumerate([90_000_000 + n for n in range(18, 32)] + [90_000_000]):
        agregar("PACIENTE", tipo_doc="DNI", nro_doc=documento,
                fecha_nacimiento=inicio_mes - timedelta(days=365 * (25 + i)), sexo="F" if i % 2 else "M")
    for i, nombre in enumerate(("Clinica medica", "Cardiologia", "Traumatologia", "Reserva")):
        agregar("SECTOR", id_sector=i, nombre_sector=nombre)
    for i, nombre in enumerate(("Clinica medica", "Cardiologia", "Traumatologia")):
        agregar("ESPECIALIDAD", id_especialidad=i, nombre_especialidad=nombre, descripcion_especialidad=f"Especialidad de prueba: {nombre}")
    for i in range(6):
        # Numeración discontinua: 101, 103, 201, 203, 301, 303.
        habitacion = (i // 2 + 1) * 100 + (1 if i % 2 == 0 else 3)
        agregar("HABITACION", nro_habitacion=habitacion, piso=habitacion // 100, orientacion="NEOS"[i % 4], id_sector=i // 2)
        for cama in (1, 2, 4):
            agregar("CAMA", nro_habitacion=habitacion, nro_cama=cama, estado_cama="Libre")
    camas = datos["CAMA"]
    for i, paciente in enumerate(datos["PACIENTE"]):
        inicio, fin = inicio_mes + timedelta(days=12), None
        if i >= 8:
            inicio, fin = inicio_mes + timedelta(days=1), inicio_mes + timedelta(days=5)
        if i == 14:
            inicio, fin = inicio_mes - timedelta(days=3), inicio_mes - timedelta(days=2)
        agregar("INTERNACION", id_int=i, fecha_inicio_int=inicio, fecha_fin_int=fin, tipo_doc="DNI", nro_doc=paciente["nro_doc"],
                matricula=None if i == 1 else (1001 if i == 14 else 1000 + (i % 3) * 6 + 5))
        cama = camas[i] if i < 8 else camas[[6, 9, 12, 15, 13, 16, 0][i - 8]]
        agregar("ASIGNADO_A", id_int=i, fecha_asignacion=inicio, hora_asignacion=time(8), nro_habitacion=cama["nro_habitacion"], nro_cama=cama["nro_cama"])
        if i < 8:
            cama["estado_cama"] = "Ocupada"
    # Traslado temporal y retorno a la misma cama, sin doble ocupación.
    for desplazamiento, indice in ((13, 8), (14, 0)):
        agregar("ASIGNADO_A", id_int=0, fecha_asignacion=inicio_mes + timedelta(days=desplazamiento), hora_asignacion=time(9),
                nro_habitacion=camas[indice]["nro_habitacion"], nro_cama=camas[indice]["nro_cama"])
    for i in range(18):
        agregar("SE_ESPECIALIZA", matricula=1000 + i, id_especialidad=i // 6, hace_guardia=True)
        agregar("PERIODO_DE_VACACIONES", nro_vacacion=i, matricula=1000 + i,
                fecha_inicio_vac=inicio_mes - timedelta(days=20), fecha_fin_vac=inicio_mes - timedelta(days=10))
    dias = ("LU", "MA", "MI", "JU", "VI", "SA", "DO")
    # Cobertura a precisión TIME(0), compatible con el CHECK actual (fin >= inicio).
    # No se usa un turno nocturno que el esquema actual rechazaría.
    for dia in range(fin_mes.day):
        fecha_turno = inicio_mes + timedelta(days=dia)
        for franja in range(3):
            id_turno = dia * 3 + franja
            agregar("TURNO", id_turno=id_turno, fecha_turno=fecha_turno,
                    hora_inicio_turno=time(franja * 8), hora_fin_turno=time(franja * 8 + 7, 59, 59))
            agregar("RONDA", cod_ronda=id_turno, id_turno=id_turno, dia_sem=dias[fecha_turno.weekday()])
            for habitacion in datos["HABITACION"]:
                agregar("ES_PUNTO_DE_CONTROL_DE", cod_ronda=id_turno, nro_habitacion=habitacion["nro_habitacion"])
            for especialidad in range(3):
                medico = 1000 + especialidad * 6 + (dia % 2) * 3 + franja
                agregar("HACE_GUARDIA_EN", matricula=medico, id_especialidad=especialidad, id_turno=id_turno)
                if dia in (16, 20) and franja == 1:
                    id_recorrido = len(datos["RECORRIDO"])
                    agregar("RECORRIDO", id_recorrido=id_recorrido, fecha_recorrido=fecha_turno, hora_recorrido=time(10),
                            cod_ronda=id_turno, matricula=medico, id_especialidad=especialidad)
                    for internacion in range(8):
                        if internacion == 1 or internacion % 3 != especialidad:
                            continue
                        id_coment = len(datos["COMENTARIO"])
                        agregar("COMENTARIO", id_coment=id_coment, texto=f"DATO SINTETICO. Control de recorrido de la internacion {internacion}. Sin novedades en esta prueba.")
                        agregar("REGISTRA", id_coment=id_coment, id_int=internacion, id_recorrido=id_recorrido)
    validar_datos(datos, fecha)
    return datos


def validar_datos(datos, fecha):
    def exigir(condicion, mensaje):
        if not condicion:
            raise ValueError(mensaje)

    for tabla, columnas in CLAVES.items():
        claves = [tuple(fila[c] for c in columnas) for fila in datos[tabla]]
        exigir(len(claves) == len(set(claves)), f"PK duplicada en {tabla}")
    for (tabla, columna), destino in REFERENCIAS.items():
        ids = {fila[IDENTIDADES[destino]] for fila in datos[destino]}
        exigir(all(f[columna] in ids for f in datos[tabla]), f"FK inválida {tabla}.{columna}")
    personas = {(f["tipo_doc"], f["nro_doc"]): f for f in datos["PERSONA"]}
    pacientes = {(f["tipo_doc"], f["nro_doc"]) for f in datos["PACIENTE"]}
    medicos = {f["matricula"]: f for f in datos["MEDICO"]}
    especializaciones = {(f["matricula"], f["id_especialidad"]) for f in datos["SE_ESPECIALIZA"]}
    habitaciones = {f["nro_habitacion"] for f in datos["HABITACION"]}
    camas = {(f["nro_habitacion"], f["nro_cama"]): f for f in datos["CAMA"]}
    internaciones = {f["id_int"]: f for f in datos["INTERNACION"]}
    for tabla in ("PACIENTE", "MEDICO"):
        exigir(all((f["tipo_doc"], f["nro_doc"]) in personas for f in datos[tabla]), f"Persona faltante en {tabla}")
    for p in personas.values():
        exigir(1_000_000 <= p["nro_doc"] <= 99_999_999 and 0 < len(p["apellido"]) <= 20 and 0 < len(p["nombre_persona"]) <= 20, "Persona inválida")
        exigir(p["es_paciente"] == ((p["tipo_doc"], p["nro_doc"]) in pacientes), "Indicador de paciente inconsistente")
    for i in internaciones.values():
        exigir((i["tipo_doc"], i["nro_doc"]) in pacientes, "Paciente inexistente")
        exigir(i["fecha_fin_int"] is None or i["fecha_fin_int"] >= i["fecha_inicio_int"], "Fechas de internación inválidas")
        if i["matricula"] is not None:
            m = medicos[i["matricula"]]
            exigir((m["tipo_doc"], m["nro_doc"]) != (i["tipo_doc"], i["nro_doc"]), "Médico principal igual al paciente")
    exigir(pacientes == {(f["tipo_doc"], f["nro_doc"]) for f in internaciones.values()}, "Paciente sin internación")
    exigir(all(h > 0 for h in habitaciones) and all(c[1] > 0 and c[0] in habitaciones for c in camas), "Numeración inválida")
    exigir(all(f["nro_habitacion"] in habitaciones for f in datos["ES_PUNTO_DE_CONTROL_DE"]), "Punto de control inválido")
    exigir(all(f["matricula"] in medicos for f in datos["SE_ESPECIALIZA"] + datos["PERIODO_DE_VACACIONES"]), "Médico inexistente")
    for v in datos["PERIODO_DE_VACACIONES"]:
        exigir(v["nro_vacacion"] >= 0 and v["fecha_inicio_vac"] < v["fecha_fin_vac"], "Vacaciones inválidas")
    turnos = {f["id_turno"]: f for f in datos["TURNO"]}
    rondas = {f["cod_ronda"]: f for f in datos["RONDA"]}
    for r in rondas.values():
        exigir(r["dia_sem"] == ("LU", "MA", "MI", "JU", "VI", "SA", "DO")[turnos[r["id_turno"]]["fecha_turno"].weekday()], "Día de ronda incorrecto")
    cobertura = Counter()
    fechas_por_medico = defaultdict(set)
    cantidad_por_mes = Counter()
    for g in datos["HACE_GUARDIA_EN"]:
        exigir((g["matricula"], g["id_especialidad"]) in especializaciones, "Especialización faltante")
        turno = turnos[g["id_turno"]]
        dia = turno["fecha_turno"]
        exigir(turno["hora_inicio_turno"] < turno["hora_fin_turno"], "Turno incompatible con CHECK actual")
        exigir(not any(v["matricula"] == g["matricula"] and v["fecha_inicio_vac"] <= dia <= v["fecha_fin_vac"] for v in datos["PERIODO_DE_VACACIONES"]), "Guardia en vacaciones")
        cobertura[(g["id_turno"], g["id_especialidad"])] += 1
        fechas_por_medico[g["matricula"]].add(dia)
        cantidad_por_mes[(g["matricula"], dia.year, dia.month)] += 1
    exigir(all(cobertura[(t, e["id_especialidad"])] == 1 for t in turnos for e in datos["ESPECIALIDAD"]), "Cobertura incompleta o duplicada")
    exigir(all(len([t for t in turnos.values() if t["fecha_turno"] == d]) == 3 for d in {t["fecha_turno"] for t in turnos.values()}), "No hay tres turnos diarios")
    for dias in fechas_por_medico.values():
        exigir(all(d + timedelta(days=1) not in dias for d in dias), "Guardias consecutivas")
    exigir(all(n <= medicos[m]["max_guardias"] for (m, _, _), n in cantidad_por_mes.items()), "Máximo de guardias excedido")
    recorridos = {f["id_recorrido"]: f for f in datos["RECORRIDO"]}
    guardias = {(f["id_turno"], f["matricula"], f["id_especialidad"]) for f in datos["HACE_GUARDIA_EN"]}
    for r in recorridos.values():
        exigir(r["fecha_recorrido"] <= fecha and (r["matricula"], r["id_especialidad"]) in especializaciones, "Recorrido inválido")
        turno = turnos[rondas[r["cod_ronda"]]["id_turno"]]
        exigir(turno["fecha_turno"] == r["fecha_recorrido"] and turno["hora_inicio_turno"] <= r["hora_recorrido"] <= turno["hora_fin_turno"], "Recorrido fuera del turno")
        exigir((turno["id_turno"], r["matricula"], r["id_especialidad"]) in guardias, "Autor de recorrido fuera de guardia")
    # Reconstruir intervalos de ocupación a partir de cada asignación y del egreso.
    intervalos = defaultdict(list)
    actual = set()
    for id_int, internacion in internaciones.items():
        asignaciones = sorted((a for a in datos["ASIGNADO_A"] if a["id_int"] == id_int), key=lambda a: (a["fecha_asignacion"], a["hora_asignacion"]))
        for posicion, a in enumerate(asignaciones):
            cama = (a["nro_habitacion"], a["nro_cama"])
            exigir(cama in camas and internacion["fecha_inicio_int"] <= a["fecha_asignacion"] <= (internacion["fecha_fin_int"] or fecha), "Asignación fuera de internación")
            inicio = datetime.combine(a["fecha_asignacion"], a["hora_asignacion"])
            fin = datetime.max
            if posicion + 1 < len(asignaciones):
                siguiente = asignaciones[posicion + 1]
                fin = datetime.combine(siguiente["fecha_asignacion"], siguiente["hora_asignacion"])
            elif internacion["fecha_fin_int"]:
                fin = datetime.combine(internacion["fecha_fin_int"], time(23, 59, 59))
            else:
                actual.add(cama)
            intervalos[cama].append((inicio, fin))
    for periodos in intervalos.values():
        ordenados = sorted(periodos)
        exigir(all(a[1] <= b[0] for a, b in zip(ordenados, ordenados[1:])), "Doble ocupación de cama")
    exigir(all((c["estado_cama"] == "Ocupada") == (clave in actual) for clave, c in camas.items()), "Estado actual de cama inconsistente")
    for registro in datos["REGISTRA"]:
        r, i = recorridos[registro["id_recorrido"]], internaciones[registro["id_int"]]
        exigir(i["fecha_inicio_int"] <= r["fecha_recorrido"] <= (i["fecha_fin_int"] or fecha), "Comentario fuera de internación")
        exigir(any(a["id_int"] == i["id_int"] and a["fecha_asignacion"] <= r["fecha_recorrido"] for a in datos["ASIGNADO_A"]), "Comentario sin cama asignada")


def identificador(valor: str) -> str:
    if not valor or len(valor) > 128:
        raise ValueError("Identificador SQL inválido")
    return "[" + valor.replace("]", "]]") + "]"


def literal(valor):
    if valor is None:
        return "NULL"
    if isinstance(valor, bool):
        return "1" if valor else "0"
    if isinstance(valor, int):
        return str(valor)
    if isinstance(valor, bytes):
        return "0x" + valor.hex().upper()
    if isinstance(valor, date):
        return f"CONVERT(date, '{valor:%Y%m%d}', 112)"
    if isinstance(valor, time):
        return f"CONVERT(time(0), '{valor:%H:%M:%S}')"
    return "N'" + valor.replace("'", "''") + "'"


def emitir_sql(datos, fecha, semilla=6, esquema="dbo", columna_ingreso="fecha_de_ingreso"):
    if columna_ingreso not in ("fecha_de_ingreso", "fecha_ingreso"):
        raise ValueError("Nombre de columna de ingreso no admitido")
    lineas = [
        "-- DATOS SINTETICOS. Generado por scripts/generar_datos_hospital.py.",
        f"-- Referencia: {fecha.isoformat()}; semilla: {semilla}; diccionarios en docs/.",
        "-- Ejecutar SOLO sobre las 18 tablas VACIAS de una base Hospital de pruebas.",
        "-- No borra datos, no cambia el esquema, no desactiva constraints ni reseedea identidades.",
        "-- Sin transaccion: si un error interrumpe la carga, puede quedar parcial; no reejecutar sobre ella.",
        "-- En SSMS ejecutar todo el archivo; en sqlcmd usar -b (detener ante errores).",
        "USE [Hospital];", "GO", "SET NOCOUNT ON;",
        "IF DB_NAME() <> N'Hospital' THROW 51005, N'La base actual debe ser Hospital.', 1;", "",
    ]
    # Todos los controles preceden al primer INSERT. No se presupone IDENTITY(0,1)
    # al resolver referencias: se capturan los IDs reales mediante SCOPE_IDENTITY.
    for tabla in TABLAS:
        nombre = f"{identificador(esquema)}.{identificador(tabla)}"
        lineas += [f"IF OBJECT_ID({literal(nombre)}, N'U') IS NULL", f"    THROW 51000, {literal('Falta la tabla ' + nombre)}, 1;"]
    for tabla in TABLAS:
        nombre = f"{identificador(esquema)}.{identificador(tabla)}"
        lineas += [f"IF EXISTS (SELECT 1 FROM {nombre})", f"    THROW 51001, {literal('Carga cancelada: la tabla ' + tabla + ' no esta vacia.')}, 1;"]
    med = f"{identificador(esquema)}.[MEDICO]"
    ronda = f"{identificador(esquema)}.[RONDA]"
    lineas += [
        f"IF COL_LENGTH({literal(med)}, {literal(columna_ingreso)}) IS NULL",
        "    THROW 51002, N'La columna de ingreso de MEDICO no coincide con el seed.', 1;",
        f"IF COL_LENGTH({literal(ronda)}, N'dia_sem') < 2",
        "    THROW 51003, N'RONDA.dia_sem necesita al menos dos caracteres.', 1;",
        f"IF CONVERT(date, SYSDATETIME()) < {literal(max(r['fecha_recorrido'] for r in datos['RECORRIDO']))}",
        "    THROW 51004, N'El seed contiene recorridos futuros para la fecha de este servidor.', 1;", "",
    ]
    for tabla in ORDEN:
        lineas += [f"-- {tabla}: {len(datos[tabla])} filas"]
        for fila in datos[tabla]:
            columnas, valores = [], []
            for columna, valor in fila.items():
                if IDENTIDADES.get(tabla) == columna:
                    continue
                destino = REFERENCIAS.get((tabla, columna))
                columnas.append(identificador(columna_ingreso if tabla == "MEDICO" and columna == "fecha_de_ingreso" else columna))
                valores.append(f"@{destino}_{valor}" if destino else literal(valor))
            lineas.append(f"INSERT INTO {identificador(esquema)}.{identificador(tabla)} ({', '.join(columnas)}) VALUES ({', '.join(valores)});")
            if tabla in IDENTIDADES:
                tipo = "tinyint" if tabla in ("SECTOR", "ESPECIALIDAD") else "int"
                lineas.append(f"DECLARE @{tabla}_{fila[IDENTIDADES[tabla]]} {tipo} = CONVERT({tipo}, SCOPE_IDENTITY());")
        lineas.append("")
    lineas.append("-- Conteos finales (los identificadores reales pueden diferir de los del generador).")
    lineas.append("\nUNION ALL\n".join(f"SELECT {literal(tabla)} AS tabla, COUNT_BIG(*) AS cantidad FROM {identificador(esquema)}.{identificador(tabla)}" for tabla in TABLAS) + ";")
    return "\n".join(lineas) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fecha-referencia", type=date.fromisoformat, default=date.today())
    parser.add_argument("--semilla", type=int, default=6)
    parser.add_argument("--esquema", default="dbo")
    parser.add_argument("--columna-fecha-ingreso", choices=("fecha_de_ingreso", "fecha_ingreso"), default="fecha_de_ingreso")
    parser.add_argument("--salida", type=Path, default=RAIZ / "db/seed/poblar_hospital.sql")
    args = parser.parse_args()
    datos = generar(args.fecha_referencia, args.semilla)
    contenido = emitir_sql(datos, args.fecha_referencia, args.semilla, args.esquema, args.columna_fecha_ingreso)
    args.salida.parent.mkdir(parents=True, exist_ok=True)
    # BOM para que SSMS identifique el archivo Unicode y conserve tildes.
    args.salida.write_text(contenido, encoding="utf-8-sig")
    print(f"Generado: {args.salida}")
    for tabla in TABLAS:
        print(f"{tabla}: {len(datos[tabla])}")


if __name__ == "__main__":
    main()
