Actualización vigente 2026-11-22: guardias mensuales, ingreso/traslado/egreso y vistas de pacientes están integrados y probados en Hospital local. Se instalaron los cinco índices y la migración aditiva de activo. Las transacciones pertenecen a los procedimientos SQL; la aplicación solo los invoca. Ver [correcciones e inconsistencias pendientes](solicitudes-db.md). Las afirmaciones anteriores que indican que estas funciones faltan quedan como antecedentes.

Se debe implementar procedimientos almacenados transaccionales para:

1. Ingreso de un paciente
    - Crear la internación.
    - Asignar una habitación y cama.
    - Cambiar `CAMA.estado_cama` de 'Libre' a 'Ocupada'.
    - Todo debe confirmarse o deshacerse completo.
2. Egreso
    - Verificar que la internación esté activa.
    - Registrar `fecha_fin_int`.
    - Liberar la cama.
    - Cambiar `CAMA.estado_cama` a 'Libre'.
3. Traslado
    - Verificar que la cama destino esté libre.
    - Liberar la cama anterior.
    - Ocupar la nueva cama.
    - Insertar el nuevo registro en `ASIGNADO_A`.
    - Si dos usuarios intentan ocupar la misma cama, solo uno debe poder lograrlo.
4. Asignación de una cama
    - Validar disponibilidad y modificar el estado de la cama dentro de la misma transacción.
