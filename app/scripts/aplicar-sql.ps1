param([switch]$Verificar, [switch]$Probar)
$ErrorActionPreference = 'Stop'
$raizProyecto = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$archivoConexion = Join-Path $raizProyecto 'app\.local\database.json'
if (-not (Test-Path -LiteralPath $archivoConexion)) { throw 'Guardá la conexión desde /configuracion antes de instalar.' }
$conexion = Get-Content -LiteralPath $archivoConexion -Raw -Encoding utf8 | ConvertFrom-Json
if ($conexion.baseDatos -ne 'Hospital') { throw 'Este instalador solo admite la base Hospital.' }
$destino = $conexion.servidor
if ($conexion.puerto) { $destino = "$destino,$($conexion.puerto)" }
$argumentos = @('-S', $destino, '-d', 'Hospital', '-b', '-I', '-r', '1', '-f', '65001')
if ($conexion.confiarCertificado) { $argumentos += '-C' }
if ($conexion.cifrar) { $argumentos += '-N' }
if ($conexion.autenticacion -eq 'windows') { $argumentos += '-E' }
elseif ($conexion.autenticacion -eq 'sql') { $argumentos += @('-U', $conexion.usuario) }
else { throw 'Autenticación no reconocida.' }
# SQLCMDPASSWORD evita exponer la contraseña en argumentos, logs o archivos.
$contrasenaAnterior = $env:SQLCMDPASSWORD
try {
    if ($conexion.autenticacion -eq 'sql') { $env:SQLCMDPASSWORD = $conexion.contrasena }
    & sqlcmd @argumentos -Q "IF DB_NAME() <> 'Hospital' THROW 54000, 'Base incorrecta.', 1; IF COL_LENGTH('dbo.PERSONA','nro_doc') IS NULL OR COL_LENGTH('dbo.CAMA','estado_cama') IS NULL OR ISNULL(COLUMNPROPERTY(OBJECT_ID('dbo.INTERNACION'),'id_int','IsIdentity'),0) <> 1 OR ISNULL(COLUMNPROPERTY(OBJECT_ID('dbo.TURNO'),'id_turno','IsIdentity'),0) <> 1 THROW 54001, 'Esquema incompatible.', 1;"
    if ($LASTEXITCODE -ne 0) { throw 'Falló la comprobación previa.' }
    if (-not $Verificar) {
        # Lista explícita: nunca recrear la base. Los seeds de usuarios solo
        # agregan las cuentas del commit si faltan; no reemplazan contraseñas.
        $archivos = @(
            'db/scripts/compatibilidad_app.sql',
            'db/scripts/users.sql', 'db/seed/user_admin.sql', 'db/seed/cargarUsers.sql',
            'db/view/Pacientes.sql', 'db/view/PacienteParticular.sql', 'db/view/Medicos.sql',
            'db/scripts/IngresarPaciente.sql', 'db/scripts/TrasladarPaciente.sql',
            'db/scripts/EgresarPaciente.sql', 'db/scripts/GenerarGuardiasMensuales.sql',
            'db/area_de_internaciones.sql', 'db/scripts/indices.sql',
            'db/scripts/auditoria_guardias.sql',
            'db/scripts/views/guardias/vw_guardias.sql',
            'db/scripts/views/comentarios/vw_comentarios_visitas_medicas.sql',
            'db/scripts/views/auditoria/vw_auditoria_guardias.sql'
        )
        foreach ($archivo in $archivos) {
            & sqlcmd @argumentos -i (Join-Path $raizProyecto $archivo)
            if ($LASTEXITCODE -ne 0) { throw "Falló $archivo. Corregí el error antes de continuar; la instalación es reejecutable." }
            Write-Output "Aplicado: $archivo"
        }
    }
    & sqlcmd @argumentos -i (Join-Path $raizProyecto 'db/scripts/verificar_integracion.sql')
    if ($LASTEXITCODE -ne 0) { throw 'La verificación de objetos instalados falló.' }
    if ($Probar) {
        foreach ($prueba in @('probar_movimientos.sql', 'probar_guardias.sql')) {
            # Solo Hospital local: las pruebas no deben tocar una base remota.
            if ($conexion.servidor.Split('\')[0] -notin @('localhost', '127.0.0.1', '.')) { throw 'Las pruebas requieren Hospital local.' }
            $salidaPrueba = [IO.Path]::GetTempFileName()
            try {
                & sqlcmd @argumentos -t 180 -i (Join-Path $raizProyecto "db/scripts/$prueba") -o $salidaPrueba
                if ($LASTEXITCODE -ne 0) { Get-Content -LiteralPath $salidaPrueba -Tail 20; throw "Falló $prueba." }
                Get-Content -LiteralPath $salidaPrueba -Tail 3
            } finally { Remove-Item -LiteralPath $salidaPrueba -Force }
        }
    }
} finally {
    $env:SQLCMDPASSWORD = $contrasenaAnterior
}
