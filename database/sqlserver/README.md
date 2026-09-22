# Base de datos SQL Server

Esquema inicial para los proyectos del portafolio. Incluye los dominios actuales:

- `portfolio.Products`: contrato de la API ASP.NET Core.
- `portfolio.Tasks`: contrato de la API FastAPI.

## Aplicar la migracion

Requiere SQL Server 2016 SP1 o superior y permisos para crear una base de datos. Ejecutar `001_initial_schema.sql` desde SQL Server Management Studio, Azure Data Studio o `sqlcmd`:

```powershell
sqlcmd -S localhost -E -i .\database\sqlserver\001_initial_schema.sql
```

La migracion crea `PortfolioDb`, el esquema `portfolio`, tablas, restricciones, indices, procedimientos almacenados y datos de ejemplo. Es idempotente para poder ejecutarse de nuevo durante el desarrollo.

## Procedimientos almacenados

Productos: `usp_Product_List`, `usp_Product_Get`, `usp_Product_Create`, `usp_Product_Update`, `usp_Product_Delete`.

Tareas: `usp_Task_List`, `usp_Task_Get`, `usp_Task_Create`, `usp_Task_Update`, `usp_Task_Delete`.

Las migraciones se numeran con el formato `NNN_descripcion.sql` y se registran en `portfolio.SchemaVersions`.

## Versionado

Esta carpeta contiene solo artefactos fuente de base de datos. No se deben versionar credenciales, backups, archivos `.bak` ni salidas generadas por herramientas SQL Server.
