#requires -Version 5.1
<#
.SYNOPSIS
Prepara Hospital con el esquema y seed del repositorio y ejecuta la app en localhost.
.EXAMPLE
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\iniciar-local.ps1
.EXAMPLE
.\iniciar-local.ps1 -Servidor 'localhost\SQLEXPRESS' -PuertoSql 0 -SoloPreparar
#>
[CmdletBinding()]
param(
    [string]$Servidor,
    [ValidateRange(0, 65535)][int]$PuertoSql = 0,
    [ValidateSet('windows', 'sql')][string]$Autenticacion,
    [string]$UsuarioSql,
    [SecureString]$ContrasenaSql,
    [SecureString]$ClaveAdmin,
    [ValidateRange(1, 65535)][int]$Puerto = 3000,
    [switch]$SoloPreparar,
    [switch]$OmitirDependencias
)
$ErrorActionPreference = 'Stop'
$raizLocal = $PSScriptRoot
$appLocal = Join-Path $raizLocal 'app'
$carpetaLocal = Join-Path $appLocal '.local'
$archivoConexionLocal = Join-Path $carpetaLocal 'database.json'
$archivoEntornoLocal = Join-Path $appLocal '.env.local'
$archivoEsquemaLocal = Join-Path $raizLocal 'db\scripts\CREATE DATABASE Hospital;.sql'
$archivoSeedLocal = Join-Path $raizLocal 'db\seed\poblar_hospital.sql'

foreach ($herramienta in @('node', 'npm.cmd', 'sqlcmd')) {
    if (-not (Get-Command $herramienta -ErrorAction SilentlyContinue)) {
        throw "Falta $herramienta. Instalá Node.js y SQL Server con las herramientas de línea de comandos (sqlcmd)."
    }
}
$versionNodeLocal = & node -p 'parseInt(process.versions.node)'
if ($LASTEXITCODE -ne 0 -or [int]$versionNodeLocal -lt 24) { throw 'Este arranque requiere Node.js 24 o posterior.' }
foreach ($archivo in @($archivoEsquemaLocal, $archivoSeedLocal, (Join-Path $appLocal 'package-lock.json'))) {
    if (-not (Test-Path -LiteralPath $archivo)) { throw "Falta el archivo del proyecto: $archivo" }
}

# Reutilizar la configuración guardada. Los parámetros explícitos tienen prioridad.
$guardadaLocal = $null
if (Test-Path -LiteralPath $archivoConexionLocal) {
    $guardadaLocal = Get-Content -LiteralPath $archivoConexionLocal -Raw -Encoding utf8 | ConvertFrom-Json
    if ($guardadaLocal.baseDatos -ne 'Hospital') { throw 'La conexión guardada apunta a otra base. Configurá Hospital antes de usar este arranque.' }
}
if (-not $Servidor) { $Servidor = if ($guardadaLocal) { $guardadaLocal.servidor } else { 'localhost' } }
$partesServidorLocal = $Servidor.Split('\')
if ($partesServidorLocal.Count -gt 2 -or $partesServidorLocal[0] -notin @('localhost', '127.0.0.1', '.')) {
    throw 'Este script solo prepara SQL Server local: localhost, 127.0.0.1 o localhost\INSTANCIA.'
}
if ($partesServidorLocal.Count -eq 2 -and $partesServidorLocal[1] -notmatch '^[\w$-]{1,128}$') { throw 'Nombre de instancia inválido.' }
if (-not $Autenticacion) { $Autenticacion = if ($guardadaLocal) { $guardadaLocal.autenticacion } else { 'windows' } }
$puertoConexionLocal = if ($PSBoundParameters.ContainsKey('PuertoSql')) {
    if ($PuertoSql -eq 0) { $null } else { $PuertoSql }
} elseif ($partesServidorLocal.Count -eq 2) { $null }
elseif ($guardadaLocal -and -not $PSBoundParameters.ContainsKey('Servidor')) { $guardadaLocal.puerto }
else { 1433 }
if ($partesServidorLocal.Count -eq 2 -and $puertoConexionLocal) { throw 'Usá instancia sin puerto, o servidor sin instancia con puerto explícito.' }
$passwordConexionLocal = ''
if ($Autenticacion -eq 'sql') {
    if (-not $UsuarioSql -and $guardadaLocal) { $UsuarioSql = $guardadaLocal.usuario }
    if ($ContrasenaSql) {
        $passwordConexionLocal = ([PSCredential]::new($UsuarioSql, $ContrasenaSql)).GetNetworkCredential().Password
    } elseif ($guardadaLocal -and $guardadaLocal.autenticacion -eq 'sql' -and $guardadaLocal.usuario -eq $UsuarioSql) {
        $passwordConexionLocal = $guardadaLocal.contrasena
    } else { $passwordConexionLocal = $env:DB_PASSWORD }
    if (-not $UsuarioSql -or -not $passwordConexionLocal) { throw 'Para autenticación SQL indicá -UsuarioSql y -ContrasenaSql (SecureString), o usá la conexión guardada.' }
} else { $UsuarioSql = '' }
$conexionLocal = [ordered]@{
    servidor = $Servidor; puerto = $puertoConexionLocal; baseDatos = 'Hospital'
    autenticacion = $Autenticacion; usuario = $UsuarioSql; contrasena = $passwordConexionLocal
    cifrar = $(if ($guardadaLocal) { [bool]$guardadaLocal.cifrar } else { $true })
    confiarCertificado = $(if ($guardadaLocal) { [bool]$guardadaLocal.confiarCertificado } else { $true })
}
$destinoSqlLocal = $Servidor
if ($puertoConexionLocal) { $destinoSqlLocal = "$Servidor,$puertoConexionLocal" }
$argsSqlLocal = @('-S', $destinoSqlLocal, '-b', '-I', '-r', '1', '-f', '65001', '-l', '10', '-t', '180')
if ($conexionLocal.cifrar) { $argsSqlLocal += '-N' }
if ($conexionLocal.confiarCertificado) { $argsSqlLocal += '-C' }
if ($Autenticacion -eq 'windows') { $argsSqlLocal += '-E' } else { $argsSqlLocal += @('-U', $UsuarioSql) }
$opcionesSqlLocal = 'SET NOCOUNT ON; SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;'

function Consultar-Local([string]$Base, [string]$Consulta) {
    $resultado = & sqlcmd @argsSqlLocal -d $Base -h -1 -W -Q "$opcionesSqlLocal $Consulta"
    if ($LASTEXITCODE -ne 0) { throw 'Falló la consulta SQL. Revisá que SQL Server esté iniciado, el destino y los permisos de la cuenta.' }
    return ($resultado -join "`n").Trim()
}
function Aplicar-Local([string]$Base, [string]$Archivo) {
    & sqlcmd @argsSqlLocal -d $Base -i $Archivo
    if ($LASTEXITCODE -ne 0) { throw "Falló la ejecución de $Archivo. No se eliminará la base ni se reintentará el seed sobre datos parciales." }
}
function Secreto-Local {
    $bytes = New-Object byte[] 48
    $generador = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $generador.GetBytes($bytes) } finally { $generador.Dispose() }
    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

$passwordSqlAnteriorLocal = $env:SQLCMDPASSWORD
$passwordAdminAnteriorLocal = $env:HOSPITAL_CLAVE_ADMIN
$conexionAnteriorLocal = if (Test-Path -LiteralPath $archivoConexionLocal) { [IO.File]::ReadAllBytes($archivoConexionLocal) } else { $null }
$configuracionEscritaLocal = $false
$preparadoLocal = $false
$temporalesLocal = New-Object 'System.Collections.Generic.List[string]'
try {
    if ($Autenticacion -eq 'sql') { $env:SQLCMDPASSWORD = $passwordConexionLocal }
    $baseExisteLocal = Consultar-Local 'master' "SELECT CASE WHEN DB_ID(N'Hospital') IS NULL THEN 0 ELSE 1 END;"
    if ($baseExisteLocal -eq '0') {
        Write-Host 'Creando Hospital con el esquema de db/scripts...'
        Aplicar-Local 'master' $archivoEsquemaLocal
    } elseif ($baseExisteLocal -ne '1') { throw 'No se pudo determinar si Hospital existe.' }

    $tablasLocal = @('PERSONA','PACIENTE','MEDICO','SECTOR','HABITACION','CAMA','INTERNACION','ASIGNADO_A','ESPECIALIDAD','SE_ESPECIALIZA','PERIODO_DE_VACACIONES','TURNO','HACE_GUARDIA_EN','RONDA','ES_PUNTO_DE_CONTROL_DE','RECORRIDO','COMENTARIO','REGISTRA')
    $tablaValoresLocal = ($tablasLocal | ForEach-Object { "(N'$_')" }) -join ','
    $faltantesLocal = Consultar-Local 'Hospital' "SELECT COUNT(*) FROM (VALUES $tablaValoresLocal) t(nombre) WHERE OBJECT_ID(N'dbo.'+t.nombre,N'U') IS NULL;"
    if ($faltantesLocal -ne '0') { throw 'Hospital existe pero su esquema está incompleto. No se modificará ni reemplazará automáticamente.' }
    $conteosLocal = ($tablasLocal | ForEach-Object { "SELECT 1 AS tiene_datos WHERE EXISTS(SELECT 1 FROM dbo.[$_])" }) -join ' UNION ALL '
    $conDatosLocal = Consultar-Local 'Hospital' "SELECT COUNT(*) FROM ($conteosLocal) t;"
    if ($conDatosLocal -eq '0') {
        Write-Host 'Cargando el seed existente dentro de una transacción...'
        $wrapperSeedLocal = [IO.Path]::GetTempFileName()
        $temporalesLocal.Add($wrapperSeedLocal)
        # sqlcmd mantiene la conexión y la transacción entre los GO del seed.
        # -b cierra la conexión ante error y revierte la carga incompleta.
        $textoSeedLocal = "USE Hospital;`r`nGO`r`n$opcionesSqlLocal`r`nSET XACT_ABORT ON;`r`nSET TRANSACTION ISOLATION LEVEL SERIALIZABLE;`r`nBEGIN TRANSACTION;`r`nGO`r`n:r `"$archivoSeedLocal`"`r`nGO`r`nCOMMIT TRANSACTION;`r`nGO`r`n"
        [IO.File]::WriteAllText($wrapperSeedLocal, $textoSeedLocal, [Text.UTF8Encoding]::new($true))
        Aplicar-Local 'Hospital' $wrapperSeedLocal
    } else { Write-Host 'Hospital ya contiene datos: se conservan y no se vuelve a ejecutar el seed.' }

    New-Item -ItemType Directory -Path $carpetaLocal -Force | Out-Null
    $marcaDependenciasLocal = Join-Path $carpetaLocal 'dependencias.sha256'
    $hashDependenciasLocal = (Get-FileHash -LiteralPath (Join-Path $appLocal 'package-lock.json') -Algorithm SHA256).Hash
    $dependenciasListasLocal = (Test-Path -LiteralPath (Join-Path $appLocal 'node_modules\next\package.json')) -and (Test-Path -LiteralPath (Join-Path $appLocal 'node_modules\bcryptjs\package.json')) -and (Test-Path -LiteralPath $marcaDependenciasLocal) -and ((Get-Content -LiteralPath $marcaDependenciasLocal -Raw).Trim() -eq $hashDependenciasLocal)
    if (-not $OmitirDependencias -and -not $dependenciasListasLocal) {
        Write-Host 'Instalando dependencias de app con npm ci...'
        Push-Location $appLocal
        try { & npm.cmd ci; if ($LASTEXITCODE -ne 0) { throw 'Falló npm ci. Revisá la conexión a internet y la versión de Node.js.' } }
        finally { Pop-Location }
        [IO.File]::WriteAllText($marcaDependenciasLocal, $hashDependenciasLocal)
    }
    if (-not (Test-Path -LiteralPath (Join-Path $appLocal 'node_modules\bcryptjs\package.json'))) { throw 'Faltan dependencias; ejecutá npm ci desde app o quitá -OmitirDependencias.' }

    $textoEntornoLocal = if (Test-Path -LiteralPath $archivoEntornoLocal) { [IO.File]::ReadAllText($archivoEntornoLocal) } else { '' }
    if ($env:AUTH_SECRET) {
        if ($env:AUTH_SECRET.Length -lt 32) { throw 'AUTH_SECRET del entorno debe tener al menos 32 caracteres.' }
    } elseif ($textoEntornoLocal -match '(?m)^\s*AUTH_SECRET\s*=\s*(.*)$') {
        if ($Matches[1].Trim().Trim([char]34).Trim([char]39).Length -lt 32) { throw 'AUTH_SECRET de app/.env.local debe tener al menos 32 caracteres.' }
    } else {
        [IO.File]::WriteAllText($archivoEntornoLocal, $textoEntornoLocal.TrimEnd() + "`nAUTH_SECRET=$(Secreto-Local)`n", [Text.UTF8Encoding]::new($false))
    }

    # Crear el administrador antes del seed de usuarios para no asignarle una
    # contraseña desconocida. Si ya existe, conservar su hash y su estado.
    Aplicar-Local 'Hospital' (Join-Path $raizLocal 'db\scripts\users.sql')
    $adminExisteLocal = Consultar-Local 'Hospital' "SELECT COUNT(*) FROM dbo.USUARIO WHERE username=N'admin';"
    if ($adminExisteLocal -eq '0') {
        $claveNuevaLocal = if ($ClaveAdmin) { ([PSCredential]::new('admin', $ClaveAdmin)).GetNetworkCredential().Password } else { Secreto-Local }
        if ($claveNuevaLocal.Length -lt 12 -or [Text.Encoding]::UTF8.GetByteCount($claveNuevaLocal) -gt 72) { throw 'La clave admin debe tener al menos 12 caracteres y hasta 72 bytes UTF-8 para bcrypt.' }
        $env:HOSPITAL_CLAVE_ADMIN = $claveNuevaLocal
        Push-Location $appLocal
        try {
            $hashAdminLocal = & node --input-type=module -e "import bcrypt from 'bcryptjs'; console.log(await bcrypt.hash(process.env.HOSPITAL_CLAVE_ADMIN,12));"
            if ($LASTEXITCODE -ne 0 -or $hashAdminLocal -notmatch '^\$2[aby]\$\d\d\$[./A-Za-z0-9]{53}$') { throw 'No se pudo generar el hash bcrypt del administrador.' }
        } finally { Pop-Location; $env:HOSPITAL_CLAVE_ADMIN = $passwordAdminAnteriorLocal }
        $null = Consultar-Local 'Hospital' "INSERT dbo.USUARIO(username,password_hash,rol) VALUES(N'admin','$hashAdminLocal','admin');"
        Write-Host 'Cuenta web creada: admin'
        Write-Host "Contraseña inicial (guardala ahora): $claveNuevaLocal"
        $claveNuevaLocal = $null
    } else { Write-Host 'La cuenta admin ya existe: se conserva su contraseña.' }

    [IO.File]::WriteAllText($archivoConexionLocal, ($conexionLocal | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    $configuracionEscritaLocal = $true
    Write-Host 'Instalando vistas, procedimientos, auditoría e índices...'
    & (Join-Path $appLocal 'scripts\aplicar-sql.ps1')
    $preparadoLocal = $true
    if ($SoloPreparar) { Write-Host 'Preparación completada. Para iniciar la aplicación, ejecutá nuevamente el script sin -SoloPreparar.' }
    else {
        Write-Host "Proyecto disponible al iniciar Next.js en http://localhost:$Puerto"
        Write-Host 'Presioná Ctrl+C para detener el servidor.'
        Push-Location $appLocal
        try { & npm.cmd run dev -- --hostname 127.0.0.1 --port $Puerto; if ($LASTEXITCODE -ne 0) { throw 'El servidor local terminó con un error.' } }
        finally { Pop-Location }
    }
} finally {
    $env:SQLCMDPASSWORD = $passwordSqlAnteriorLocal
    $env:HOSPITAL_CLAVE_ADMIN = $passwordAdminAnteriorLocal
    foreach ($temporal in $temporalesLocal) { if (Test-Path -LiteralPath $temporal) { Remove-Item -LiteralPath $temporal -Force } }
    if ($configuracionEscritaLocal -and -not $preparadoLocal) {
        if ($null -ne $conexionAnteriorLocal) { [IO.File]::WriteAllBytes($archivoConexionLocal, $conexionAnteriorLocal) }
        else { Remove-Item -LiteralPath $archivoConexionLocal -Force }
    }
}
