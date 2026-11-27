CREATE DATABASE Agro360;
GO

USE Agro360;
GO

-- 1. organizacion
CREATE TABLE dbo.organizacion (
    organizacion_id INT IDENTITY(1,1) NOT NULL,
    ruc CHAR(11) NOT NULL,
    razon_social NVARCHAR(150) NOT NULL,
    tipo NVARCHAR(30) NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVA',
    CONSTRAINT PK_organizacion PRIMARY KEY (organizacion_id),
    CONSTRAINT UQ_organizacion_ruc UNIQUE (ruc),
    CONSTRAINT CK_organizacion_tipo CHECK (tipo IN (N'COOPERATIVA', N'AGROEXPORTADORA')),
    CONSTRAINT CK_organizacion_estado CHECK (estado IN (N'ACTIVA', N'INACTIVA'))
);

-- 2. plan_suscripcion
CREATE TABLE dbo.plan_suscripcion (
    plan_id INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(80) NOT NULL,
    precio_mensual DECIMAL(10,2) NOT NULL,
    precio_anual DECIMAL(10,2) NOT NULL,
    max_usuarios INT NOT NULL,
    max_parcelas INT NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVO',
    CONSTRAINT PK_plan_suscripcion PRIMARY KEY (plan_id),
    CONSTRAINT CK_plan_precios CHECK (precio_mensual >= 0 AND precio_anual >= 0),
    CONSTRAINT CK_plan_limites CHECK (max_usuarios > 0 AND max_parcelas > 0),
    CONSTRAINT CK_plan_estado CHECK (estado IN (N'ACTIVO', N'INACTIVO'))
);

-- 3. suscripcion
CREATE TABLE dbo.suscripcion (
    suscripcion_id INT IDENTITY(1,1) NOT NULL,
    organizacion_id INT NOT NULL,
    plan_id INT NOT NULL,
    periodicidad NVARCHAR(20) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVA',
    CONSTRAINT PK_suscripcion PRIMARY KEY (suscripcion_id),
    CONSTRAINT FK_suscripcion_organizacion FOREIGN KEY (organizacion_id) REFERENCES dbo.organizacion(organizacion_id),
    CONSTRAINT FK_suscripcion_plan FOREIGN KEY (plan_id) REFERENCES dbo.plan_suscripcion(plan_id),
    CONSTRAINT CK_suscripcion_periodicidad CHECK (periodicidad IN (N'MENSUAL', N'ANUAL')),
    CONSTRAINT CK_suscripcion_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT CK_suscripcion_estado CHECK (estado IN (N'ACTIVA', N'SUSPENDIDA', N'VENCIDA'))
);

-- 4. rol
CREATE TABLE dbo.rol (
    rol_id INT IDENTITY(1,1) NOT NULL,
    codigo VARCHAR(30) NOT NULL,
    nombre NVARCHAR(60) NOT NULL,
    descripcion NVARCHAR(250) NULL,
    CONSTRAINT PK_rol PRIMARY KEY (rol_id),
    CONSTRAINT UQ_rol_codigo UNIQUE (codigo)
);

-- 5. usuario
CREATE TABLE dbo.usuario (
    usuario_id INT IDENTITY(1,1) NOT NULL,
    organizacion_id INT NULL,
    rol_id INT NOT NULL,
    dni CHAR(8) NOT NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(100) NOT NULL,
    correo NVARCHAR(150) NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVO',
    CONSTRAINT PK_usuario PRIMARY KEY (usuario_id),
    CONSTRAINT FK_usuario_organizacion FOREIGN KEY (organizacion_id) REFERENCES dbo.organizacion(organizacion_id),
    CONSTRAINT FK_usuario_rol FOREIGN KEY (rol_id) REFERENCES dbo.rol(rol_id),
    CONSTRAINT UQ_usuario_correo UNIQUE (correo),
    CONSTRAINT CK_usuario_estado CHECK (estado IN (N'ACTIVO', N'INACTIVO'))
);

-- 6. sector
CREATE TABLE dbo.sector (
    sector_id INT IDENTITY(1,1) NOT NULL,
    organizacion_id INT NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    distrito NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_sector PRIMARY KEY (sector_id),
    CONSTRAINT FK_sector_organizacion FOREIGN KEY (organizacion_id) REFERENCES dbo.organizacion(organizacion_id)
);

-- 7. productor
CREATE TABLE dbo.productor (
    productor_id INT IDENTITY(1,1) NOT NULL,
    organizacion_id INT NOT NULL,
    codigo_socio VARCHAR(30) NOT NULL,
    dni CHAR(8) NOT NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(100) NOT NULL,
    fecha_afiliacion DATE NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVO',
    CONSTRAINT PK_productor PRIMARY KEY (productor_id),
    CONSTRAINT FK_productor_organizacion FOREIGN KEY (organizacion_id) REFERENCES dbo.organizacion(organizacion_id),
    CONSTRAINT UQ_productor_org_codigo UNIQUE (organizacion_id, codigo_socio),
    CONSTRAINT CK_productor_estado CHECK (estado IN (N'ACTIVO', N'INACTIVO'))
);

-- 8. parcela
CREATE TABLE dbo.parcela (
    parcela_id INT IDENTITY(1,1) NOT NULL,
    productor_id INT NOT NULL,
    sector_id INT NOT NULL,
    codigo VARCHAR(30) NOT NULL,
    nombre NVARCHAR(120) NOT NULL,
    area_hectareas DECIMAL(10,2) NOT NULL,
    latitud DECIMAL(10,7) NOT NULL,
    longitud DECIMAL(10,7) NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVA',
    CONSTRAINT PK_parcela PRIMARY KEY (parcela_id),
    CONSTRAINT FK_parcela_productor FOREIGN KEY (productor_id) REFERENCES dbo.productor(productor_id),
    CONSTRAINT FK_parcela_sector FOREIGN KEY (sector_id) REFERENCES dbo.sector(sector_id),
    CONSTRAINT CK_parcela_area CHECK (area_hectareas > 0),
    CONSTRAINT CK_parcela_latitud CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_parcela_longitud CHECK (longitud BETWEEN -180 AND 180),
    CONSTRAINT CK_parcela_estado CHECK (estado IN (N'ACTIVA', N'INACTIVA'))
);

-- 9. cultivo
CREATE TABLE dbo.cultivo (
    cultivo_id INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(80) NOT NULL,
    descripcion NVARCHAR(250) NULL,
    CONSTRAINT PK_cultivo PRIMARY KEY (cultivo_id)
);

-- 10. parcela_cultivo
CREATE TABLE dbo.parcela_cultivo (
    parcela_cultivo_id INT IDENTITY(1,1) NOT NULL,
    parcela_id INT NOT NULL,
    cultivo_id INT NOT NULL,
    variedad NVARCHAR(80) NOT NULL,
    area_sembrada DECIMAL(10,2) NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ACTIVO',
    CONSTRAINT PK_parcela_cultivo PRIMARY KEY (parcela_cultivo_id),
    CONSTRAINT FK_parcela_cultivo_parcela FOREIGN KEY (parcela_id) REFERENCES dbo.parcela(parcela_id),
    CONSTRAINT FK_parcela_cultivo_cultivo FOREIGN KEY (cultivo_id) REFERENCES dbo.cultivo(cultivo_id),
    CONSTRAINT CK_parcela_cultivo_area CHECK (area_sembrada > 0),
    CONSTRAINT CK_parcela_cultivo_estado CHECK (estado IN (N'ACTIVO', N'INACTIVO'))
);

-- 11. campania
CREATE TABLE dbo.campania (
    campania_id INT IDENTITY(1,1) NOT NULL,
    parcela_cultivo_id INT NOT NULL,
    nombre NVARCHAR(80) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'EN_CURSO',
    CONSTRAINT PK_campania PRIMARY KEY (campania_id),
    CONSTRAINT FK_campania_parcela_cultivo FOREIGN KEY (parcela_cultivo_id) REFERENCES dbo.parcela_cultivo(parcela_cultivo_id),
    CONSTRAINT CK_campania_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT CK_campania_estado CHECK (estado IN (N'PLANIFICADA', N'EN_CURSO', N'FINALIZADA'))
);

-- 12. visita_tecnica
CREATE TABLE dbo.visita_tecnica (
    visita_id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    parcela_id INT NOT NULL,
    usuario_id INT NOT NULL,
    fecha_hora DATETIME2 NOT NULL,
    estado_cultivo NVARCHAR(60) NOT NULL,
    observaciones NVARCHAR(500) NULL,
    latitud DECIMAL(10,7) NOT NULL,
    longitud DECIMAL(10,7) NOT NULL,
    fecha_sincronizacion DATETIME2 NULL,
    CONSTRAINT PK_visita_tecnica PRIMARY KEY (visita_id),
    CONSTRAINT FK_visita_parcela FOREIGN KEY (parcela_id) REFERENCES dbo.parcela(parcela_id),
    CONSTRAINT FK_visita_usuario FOREIGN KEY (usuario_id) REFERENCES dbo.usuario(usuario_id),
    CONSTRAINT CK_visita_latitud CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_visita_longitud CHECK (longitud BETWEEN -180 AND 180)
);

-- 13. plaga
CREATE TABLE dbo.plaga (
    plaga_id INT IDENTITY(1,1) NOT NULL,
    nombre_comun NVARCHAR(100) NOT NULL,
    tipo NVARCHAR(30) NOT NULL,
    descripcion NVARCHAR(250) NULL,
    CONSTRAINT PK_plaga PRIMARY KEY (plaga_id),
    CONSTRAINT CK_plaga_tipo CHECK (tipo IN (N'PLAGA', N'ENFERMEDAD'))
);

-- 14. incidencia
CREATE TABLE dbo.incidencia (
    incidencia_id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    visita_id UNIQUEIDENTIFIER NOT NULL,
    plaga_id INT NOT NULL,
    porcentaje_incidencia DECIMAL(5,2) NOT NULL,
    severidad TINYINT NOT NULL,
    observaciones NVARCHAR(500) NULL,
    CONSTRAINT PK_incidencia PRIMARY KEY (incidencia_id),
    CONSTRAINT FK_incidencia_visita FOREIGN KEY (visita_id) REFERENCES dbo.visita_tecnica(visita_id),
    CONSTRAINT FK_incidencia_plaga FOREIGN KEY (plaga_id) REFERENCES dbo.plaga(plaga_id),
    CONSTRAINT CK_incidencia_porcentaje CHECK (porcentaje_incidencia BETWEEN 0 AND 100),
    CONSTRAINT CK_incidencia_severidad CHECK (severidad BETWEEN 1 AND 5)
);

-- 15. evidencia_foto
CREATE TABLE dbo.evidencia_foto (
    foto_id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    visita_id UNIQUEIDENTIFIER NOT NULL,
    incidencia_id UNIQUEIDENTIFIER NULL,
    ubicacion_archivo NVARCHAR(300) NOT NULL,
    fecha_captura DATETIME2 NOT NULL,
    latitud DECIMAL(10,7) NOT NULL,
    longitud DECIMAL(10,7) NOT NULL,
    CONSTRAINT PK_evidencia_foto PRIMARY KEY (foto_id),
    CONSTRAINT FK_evidencia_visita FOREIGN KEY (visita_id) REFERENCES dbo.visita_tecnica(visita_id),
    CONSTRAINT FK_evidencia_incidencia FOREIGN KEY (incidencia_id) REFERENCES dbo.incidencia(incidencia_id),
    CONSTRAINT CK_evidencia_latitud CHECK (latitud BETWEEN -90 AND 90),
    CONSTRAINT CK_evidencia_longitud CHECK (longitud BETWEEN -180 AND 180)
);

-- 16. recomendacion
CREATE TABLE dbo.recomendacion (
    recomendacion_id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    visita_id UNIQUEIDENTIFIER NOT NULL,
    descripcion NVARCHAR(500) NOT NULL,
    fecha_limite DATE NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'PENDIENTE',
    visita_verificacion_id UNIQUEIDENTIFIER NULL,
    fecha_verificacion DATE NULL,
    CONSTRAINT PK_recomendacion PRIMARY KEY (recomendacion_id),
    CONSTRAINT FK_recomendacion_visita FOREIGN KEY (visita_id) REFERENCES dbo.visita_tecnica(visita_id),
    CONSTRAINT FK_recomendacion_verificacion FOREIGN KEY (visita_verificacion_id) REFERENCES dbo.visita_tecnica(visita_id),
    CONSTRAINT CK_recomendacion_estado CHECK (estado IN (N'PENDIENTE', N'CUMPLIDA', N'NO_CUMPLIDA'))
);

-- 17. producto
CREATE TABLE dbo.producto (
    producto_id INT IDENTITY(1,1) NOT NULL,
    nombre_comercial NVARCHAR(120) NOT NULL,
    ingrediente_activo NVARCHAR(120) NOT NULL,
    tipo NVARCHAR(40) NOT NULL,
    periodo_carencia_dias INT NOT NULL,
    CONSTRAINT PK_producto PRIMARY KEY (producto_id),
    CONSTRAINT CK_producto_carencia CHECK (periodo_carencia_dias >= 0)
);

-- 18. aplicacion
CREATE TABLE dbo.aplicacion (
    aplicacion_id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    visita_id UNIQUEIDENTIFIER NOT NULL,
    parcela_cultivo_id INT NOT NULL,
    producto_id INT NOT NULL,
    responsable_id INT NOT NULL,
    fecha_hora DATETIME2 NOT NULL,
    dosis DECIMAL(10,2) NOT NULL,
    unidad_dosis NVARCHAR(30) NOT NULL,
    equipo NVARCHAR(80) NOT NULL,
    motivo NVARCHAR(250) NOT NULL,
    aplicador NVARCHAR(120) NOT NULL,
    periodo_carencia_aplicado_dias INT NOT NULL,
    CONSTRAINT PK_aplicacion PRIMARY KEY (aplicacion_id),
    CONSTRAINT FK_aplicacion_visita FOREIGN KEY (visita_id) REFERENCES dbo.visita_tecnica(visita_id),
    CONSTRAINT FK_aplicacion_parcela_cultivo FOREIGN KEY (parcela_cultivo_id) REFERENCES dbo.parcela_cultivo(parcela_cultivo_id),
    CONSTRAINT FK_aplicacion_producto FOREIGN KEY (producto_id) REFERENCES dbo.producto(producto_id),
    CONSTRAINT FK_aplicacion_responsable FOREIGN KEY (responsable_id) REFERENCES dbo.usuario(usuario_id),
    CONSTRAINT CK_aplicacion_dosis CHECK (dosis > 0),
    CONSTRAINT CK_aplicacion_carencia CHECK (periodo_carencia_aplicado_dias >= 0)
);

-- 19. cosecha
CREATE TABLE dbo.cosecha (
    cosecha_id INT IDENTITY(1,1) NOT NULL,
    campania_id INT NOT NULL,
    usuario_id INT NOT NULL,
    fecha DATE NOT NULL,
    cantidad_kg DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_cosecha PRIMARY KEY (cosecha_id),
    CONSTRAINT FK_cosecha_campania FOREIGN KEY (campania_id) REFERENCES dbo.campania(campania_id),
    CONSTRAINT FK_cosecha_usuario FOREIGN KEY (usuario_id) REFERENCES dbo.usuario(usuario_id),
    CONSTRAINT CK_cosecha_cantidad CHECK (cantidad_kg > 0)
);

-- 20. lote
CREATE TABLE dbo.lote (
    lote_id INT IDENTITY(1,1) NOT NULL,
    organizacion_id INT NOT NULL,
    codigo VARCHAR(30) NOT NULL,
    fecha_conformacion DATE NOT NULL,
    destino NVARCHAR(120) NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'ABIERTO',
    CONSTRAINT PK_lote PRIMARY KEY (lote_id),
    CONSTRAINT FK_lote_organizacion FOREIGN KEY (organizacion_id) REFERENCES dbo.organizacion(organizacion_id),
    CONSTRAINT UQ_lote_org_codigo UNIQUE (organizacion_id, codigo),
    CONSTRAINT CK_lote_estado CHECK (estado IN (N'ABIERTO', N'CONFORMADO', N'DESPACHADO'))
);

-- 21. lote_cosecha
CREATE TABLE dbo.lote_cosecha (
    lote_id INT NOT NULL,
    cosecha_id INT NOT NULL,
    cantidad_asignada_kg DECIMAL(12,2) NOT NULL,
    CONSTRAINT PK_lote_cosecha PRIMARY KEY (lote_id, cosecha_id),
    CONSTRAINT FK_lote_cosecha_lote FOREIGN KEY (lote_id) REFERENCES dbo.lote(lote_id),
    CONSTRAINT FK_lote_cosecha_cosecha FOREIGN KEY (cosecha_id) REFERENCES dbo.cosecha(cosecha_id),
    CONSTRAINT CK_lote_cosecha_cantidad CHECK (cantidad_asignada_kg > 0)
);

-- 22. certificacion
CREATE TABLE dbo.certificacion (
    certificacion_id INT IDENTITY(1,1) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    descripcion NVARCHAR(250) NULL,
    CONSTRAINT PK_certificacion PRIMARY KEY (certificacion_id)
);

-- 23. parcela_certificacion
CREATE TABLE dbo.parcela_certificacion (
    parcela_certificacion_id INT IDENTITY(1,1) NOT NULL,
    parcela_id INT NOT NULL,
    certificacion_id INT NOT NULL,
    numero_certificado VARCHAR(60) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    estado NVARCHAR(20) NOT NULL DEFAULT N'VIGENTE',
    CONSTRAINT PK_parcela_certificacion PRIMARY KEY (parcela_certificacion_id),
    CONSTRAINT FK_parcela_cert_parcela FOREIGN KEY (parcela_id) REFERENCES dbo.parcela(parcela_id),
    CONSTRAINT FK_parcela_cert_certificacion FOREIGN KEY (certificacion_id) REFERENCES dbo.certificacion(certificacion_id),
    CONSTRAINT CK_parcela_cert_fechas CHECK (fecha_vencimiento >= fecha_inicio),
    CONSTRAINT CK_parcela_cert_estado CHECK (estado IN (N'VIGENTE', N'VENCIDA', N'SUSPENDIDA', N'EN_TRAMITE'))
);
GO