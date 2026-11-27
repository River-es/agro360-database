# Agro360 Suite - Base de Datos (1ASI0400)

Repositorio de artefactos de diseño e implementación de la base de datos híbrida (Microsoft SQL Server + MongoDB) para **Agro360 Suite** (Agro360 Geo y Agro360 Campo).

## Integrantes
- Oxolon Olaechea, Nelson Jireh (U202518153)
- Rengifo Del Castillo, River Martín (U20231B003)
- Sandoval Salcedo, Yuvaly David (U202020855)
- Villamar Rojas, Santiago Augusto (U202424190)

## Orden de ejecución
### SQL Server (`sql/`)
1. `01_creacion_SQL_Server.sql` — Creación de la BD `Agro360` y sus 23 tablas.
2. `02_datos_de_prueba_SQL_Server.sql` — Carga de datos de prueba.
3. `03_consultas_y_procedimientos_SQL_Server.sql` — 15 consultas (`Q01`–`Q15`), función escalar, procedimientos almacenados, trigger y pruebas.

### MongoDB (`mongodb/`)
1. `04_mongodb_creacion_y_datos.js` — Creación de `agro360_nosql`, validación `$jsonSchema`, índices y documentos.
2. `05_mongodb_consultas.js` — 10 consultas (`M01`–`M10`) con filtros en arreglos y Aggregation Pipeline.

### Diagramas editables (`diagramas/`)
- `Agro360_modelo.erd.json` (ERD Editor — VS Code)
- `Agro360_MongoDB.hck.json` (Hackolade)
