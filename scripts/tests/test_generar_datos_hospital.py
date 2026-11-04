import copy
import re
import struct
import unittest
import zlib
from datetime import date

from scripts.generar_datos_hospital import (
    RAIZ, TABLAS, diccionario, emitir_sql, generar, literal, validar_datos,
)


class DatosHospitalTest(unittest.TestCase):
    def setUp(self):
        self.fecha = date(2026, 11, 3)
        self.datos = generar(self.fecha)

    def test_datos_reproducibles_en_las_18_tablas(self):
        self.assertEqual(self.datos, generar(self.fecha))
        self.assertEqual(set(self.datos), set(TABLAS))
        self.assertTrue(all(self.datos.values()))
        self.assertEqual(len(self.datos["PERSONA"]), 32)
        self.assertEqual(len(self.datos["TURNO"]), 93)
        self.assertEqual(len(self.datos["HACE_GUARDIA_EN"]), 279)
        self.assertEqual(len(self.datos["COMENTARIO"]), 14)

    def test_diccionarios_reales_y_longitudes(self):
        nombres = set(diccionario(RAIZ / "docs/nombres-propios-ar.txt"))
        apellidos = set(diccionario(RAIZ / "docs/apellidos-es.txt"))
        for persona in self.datos["PERSONA"]:
            self.assertIn(persona["nombre_persona"], nombres)
            self.assertIn(persona["apellido"], apellidos)
            self.assertLessEqual(len(persona["nombre_persona"].encode("cp1252")), 20)
            self.assertLessEqual(len(persona["apellido"].encode("cp1252")), 20)

    def test_cuil_unico_con_digito_verificador(self):
        cuiles = [m["cuil_cuit"] for m in self.datos["MEDICO"]]
        self.assertEqual(len(cuiles), len(set(cuiles)))
        for cuil in cuiles:
            digitos = cuil.replace("-", "")
            suma = sum(int(d) * p for d, p in zip(digitos, (5, 4, 3, 2, 7, 6, 5, 4, 3, 2)))
            self.assertEqual((11 - suma % 11) % 11, int(digitos[-1]))

    def test_foto_es_png_valido_con_crc_correctos(self):
        foto = self.datos["MEDICO"][0]["foto"]
        self.assertEqual(foto[:8], b"\x89PNG\r\n\x1a\n")
        posicion = 8
        while posicion < len(foto):
            largo = struct.unpack(">I", foto[posicion:posicion + 4])[0]
            chunk = foto[posicion + 4:posicion + 8 + largo]
            crc = struct.unpack(">I", foto[posicion + 8 + largo:posicion + 12 + largo])[0]
            self.assertEqual(crc, zlib.crc32(chunk))
            if chunk[:4] == b"IDAT":
                self.assertTrue(zlib.decompress(chunk[4:]))
            posicion += 12 + largo

    def test_casos_funcionales_de_consulta(self):
        self.assertTrue(any(i["matricula"] is None for i in self.datos["INTERNACION"]))
        comentadas = {r["id_int"] for r in self.datos["REGISTRA"]}
        self.assertTrue(any(i["id_int"] not in comentadas for i in self.datos["INTERNACION"]))
        self.assertEqual({c["estado_cama"] for c in self.datos["CAMA"]}, {"Libre", "Ocupada"})
        # Sector 0 completamente ocupado; sector 3 sin habitaciones.
        habitaciones = {h["nro_habitacion"] for h in self.datos["HABITACION"] if h["id_sector"] == 0}
        self.assertTrue(all(c["estado_cama"] == "Ocupada" for c in self.datos["CAMA"] if c["nro_habitacion"] in habitaciones))
        self.assertFalse(any(h["id_sector"] == 3 for h in self.datos["HABITACION"]))
        self.assertEqual(len([a for a in self.datos["ASIGNADO_A"] if a["id_int"] == 0]), 3)

    def test_validacion_detecta_estado_y_fk_incorrectos(self):
        for tabla, columna, valor in [("CAMA", "estado_cama", "Libre"), ("HABITACION", "id_sector", 255), ("RONDA", "dia_sem", "XX")]:
            datos = copy.deepcopy(self.datos)
            datos[tabla][0][columna] = valor
            with self.assertRaises(ValueError):
                validar_datos(datos, self.fecha)

    def test_validacion_detecta_doble_ocupacion(self):
        datos = copy.deepcopy(self.datos)
        datos["ASIGNADO_A"][1]["nro_habitacion"] = datos["ASIGNADO_A"][0]["nro_habitacion"]
        datos["ASIGNADO_A"][1]["nro_cama"] = datos["ASIGNADO_A"][0]["nro_cama"]
        with self.assertRaisesRegex(ValueError, "ocupación"):
            validar_datos(datos, self.fecha)

    def test_validacion_detecta_guardia_en_vacaciones(self):
        datos = copy.deepcopy(self.datos)
        datos["PERIODO_DE_VACACIONES"][0]["fecha_inicio_vac"] = date(2026, 10, 1)
        datos["PERIODO_DE_VACACIONES"][0]["fecha_fin_vac"] = date(2026, 10, 3)
        with self.assertRaisesRegex(ValueError, "vacaciones"):
            validar_datos(datos, self.fecha)

    def test_febrero_bisiesto_y_cambio_de_anio(self):
        for referencia, dias in [(date(2024, 3, 1), 29), (date(2025, 3, 1), 28), (date(2026, 1, 3), 31)]:
            datos = generar(referencia, semilla=12)
            self.assertEqual(len(datos["TURNO"]), dias * 3)
            self.assertTrue(all(r["fecha_recorrido"] < referencia for r in datos["RECORRIDO"]))

    def test_columnas_y_orden_corresponden_al_ddl_actual(self):
        ddl = (RAIZ / "CREATE DATABASE Hospital;.sql").read_text(encoding="utf-8-sig")
        bloques = dict(re.findall(r"CREATE TABLE\s+(\w+)\s*\((.*?)\n\);", ddl, re.S))
        self.assertEqual(set(bloques), set(TABLAS))
        for tabla, filas in self.datos.items():
            columnas = set(re.findall(r"^\s*(\w+)\s+(?:VARCHAR|VARBINARY|CHAR|INT|SMALLINT|TINYINT|BIT|DATE|TIME)\b", bloques[tabla], re.M | re.I))
            self.assertEqual(set(filas[0]), columnas, tabla)
        sql = emitir_sql(self.datos, self.fecha)
        declaradas = set()
        for linea in sql.splitlines():
            if linea.startswith("DECLARE "):
                declaradas.add(re.search(r"@(\w+)", linea)[1])
            elif linea.startswith("INSERT "):
                for variable in re.findall(r"@(\w+)", linea):
                    self.assertIn(variable, declaradas)
        self.assertEqual(sql.count("INSERT INTO"), sum(map(len, self.datos.values())))

    def test_sql_no_borra_no_desactiva_integridad_y_escapa_texto(self):
        sql = emitir_sql(self.datos, self.fecha)
        instrucciones = "\n".join(l for l in sql.splitlines() if not l.startswith("--"))
        self.assertNotRegex(instrucciones, r"\b(?:DELETE|UPDATE|DROP|ALTER|TRUNCATE|CREATE|MERGE)\b")
        self.assertNotIn("IDENTITY_INSERT", instrucciones)
        self.assertNotIn("NOCHECK", instrucciones)
        self.assertIn("SCOPE_IDENTITY()", sql)
        self.assertLess(sql.index("IF EXISTS"), sql.index("INSERT INTO"))
        self.assertEqual(literal("D'Angelo"), "N'D''Angelo'")
        nuevo = emitir_sql(self.datos, self.fecha, columna_ingreso="fecha_ingreso")
        self.assertNotIn("[fecha_de_ingreso]", nuevo)
        self.assertIn("[fecha_ingreso]", nuevo)

    def test_archivo_entregado_reproduce_el_generador(self):
        guardado = (RAIZ / "db/seed/poblar_hospital.sql").read_text(encoding="utf-8-sig")
        self.assertEqual(guardado, emitir_sql(self.datos, self.fecha))


if __name__ == "__main__":
    unittest.main()
