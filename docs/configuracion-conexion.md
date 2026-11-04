# Configuración de conexión desde el frontend

La sección `/configuracion`, disponible en la navegación y en el inicio, permite cargar, guardar y probar los datos de SQL Server. Administrarla desde `http://localhost:3000` o `http://127.0.0.1:3000` (ajustar el puerto al servidor de la aplicación).

## Campos

- Servidor o servidor\instancia, por ejemplo `localhost` o `localhost\SQLEXPRESS`.
- Puerto opcional. Si se indica instancia, dejarlo vacío; para un puerto explícito usar solo el nombre del servidor. Sin instancia ni puerto se usa 1433.
- Nombre de base de datos.
- Autenticación SQL con usuario/contraseña, o Windows integrada con la cuenta del proceso que ejecuta Next.js.
- Cifrar la conexión y confiar en el certificado del servidor. Esta última opción permite certificados autofirmados locales; por defecto está desactivada.

La autenticación SQL usa `mssql` con su controlador predeterminado. Windows usa el paquete opcional `msnodesqlv8` y una cadena ODBC construida en el servidor; requiere **ODBC Driver 18 for SQL Server** instalado y permisos para la cuenta que ejecuta la aplicación. Las instancias nombradas requieren que su descubrimiento esté disponible; alternativamente usar el puerto TCP fijo de la instancia con un servidor sin sufijo.

Configuración del controlador contrastada con la [documentación oficial de node-mssql](https://github.com/tediousjs/node-mssql).

## Guardar y probar

**Guardar configuración** persiste los datos en `app/.local/database.json`. Ese directorio está excluido de Git. El archivo contiene la contraseña SQL en texto, igual que una configuración local de credenciales; no está cifrado. Se solicitan permisos restrictivos al crearlo; en Windows el acceso efectivo depende de los permisos de la carpeta. No copiarlo a entregables ni publicarlo.

La API devuelve solo la configuración pública y un indicador de contraseña guardada. Un campo de contraseña vacío conserva la anterior únicamente si servidor, puerto, base, autenticación y usuario coinciden. Cambiar el destino o usuario requiere volver a ingresarla. Guardar una conexión Windows elimina las credenciales SQL del archivo.

**Probar conexión** usa los valores actuales del formulario, abre una conexión temporal, ejecuta únicamente `SELECT 1 AS conexion_correcta` y cierra el pool. No guarda el formulario ni altera datos. Guardar no significa que la conectividad haya sido comprobada; el resultado de probar se muestra por separado y se limpia al editar.

Esta entrega configura y prueba la conexión. Los adaptadores de consulta de camas y comentarios aún no consumen esta configuración: continúan pendientes. No se implementaron escrituras ni cambios de esquema SQL.

## API y almacenamiento

| Método y ruta | Función |
| --- | --- |
| GET `/api/configuracion/conexion` | Leer configuración pública sin contraseña |
| POST `/api/configuracion/conexion` | Validar y guardar configuración local |
| POST `/api/configuracion/conexion/probar` | Probar el borrador sin guardarlo |

Las respuestas usan `Cache-Control: no-store`. Las rutas de configuración restringen el host a loopback y rechazan solicitudes de otros orígenes; las escrituras exigen JSON y origen coincidente. Es una administración para el entorno local del proyecto; no reemplaza un sistema de autenticación administrativa para despliegues remotos.

El almacenamiento escribe primero un archivo temporal y luego lo reemplaza, sin interpolar entradas en código ni en archivos de entorno. Los errores de validación son 400, acceso a configuración fuera de localhost/origen permitido 403, fallos de conexión 503 y errores internos de almacenamiento 500. No se devuelven trazas, cadenas de conexión ni mensajes SQL crudos.

## Verificación de este incremento

- 15 pruebas aisladas aprobadas: reglas existentes, validación de conexión, conservación y ocultación de contraseña, autenticación Windows, restricciones de origen y persistencia/reemplazo en un directorio temporal.
- Lint y build aprobados.
- Comprobación HTTP del formulario y API: lectura sin contraseña, 400 para configuración inválida, 403 para origen externo y 503 seguro ante destino inaccesible con ambos controladores cargados.
- No se verificó una conexión exitosa contra una instancia del usuario porque aún no se proporcionaron sus datos.
- La revisión visual/interactiva quedó pendiente: el navegador integrado falló al conectarse por un problema de metadatos del entorno.
