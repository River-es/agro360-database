USE Agro360;
GO

-- 1. organizacion
INSERT INTO dbo.organizacion (ruc, razon_social, tipo, estado) VALUES
('20450123451', N'Cooperativa Agraria Cacaotera del Huallaga', N'COOPERATIVA', N'ACTIVA'),
('20531987652', N'Agroexportadora Selva Verde S.A.C.', N'AGROEXPORTADORA', N'ACTIVA');

-- 2. plan_suscripcion
INSERT INTO dbo.plan_suscripcion (nombre, precio_mensual, precio_anual, max_usuarios, max_parcelas, estado) VALUES
(N'Plan Cooperativa Base', 290.00, 2900.00, 15, 200, N'ACTIVO'),
(N'Plan Agroexport Pro', 590.00, 5900.00, 50, 1000, N'ACTIVO');

-- 3. suscripcion
INSERT INTO dbo.suscripcion (organizacion_id, plan_id, periodicidad, fecha_inicio, fecha_fin, estado) VALUES
(1, 1, N'ANUAL', '2026-01-01', '2026-12-31', N'ACTIVA'),
(2, 2, N'ANUAL', '2026-03-01', '2027-02-28', N'ACTIVA');

-- 4. rol
INSERT INTO dbo.rol (codigo, nombre, descripcion) VALUES
('ADMIN_PLAT', N'Administrador de Plataforma', N'Gestión global de organizaciones, planes y suscripciones.'),
('GERENTE_COOP', N'Ejecutivo de Cooperativa', N'Supervisión de indicadores, trazabilidad y certificaciones.'),
('TECNICO_CAMPO', N'Técnico Agrónomo', N'Registro de visitas, incidencias, fotografías y recomendaciones en campo.'),
('RESP_CALIDAD', N'Responsable de Calidad', N'Control de cosechas, conformación de lotes y cumplimiento de carencias.');

-- 5. usuario
INSERT INTO dbo.usuario (organizacion_id, rol_id, dni, nombres, apellidos, correo, contrasena_hash, estado) VALUES
(NULL, 1, '70112233', N'Carlos', N'Mendoza Ruiz', N'admin@agro360.pe', 'sha256$a1b2c3d4e5f6', N'ACTIVO'),
(1, 2, '41223344', N'Jorge', N'Salazar Paredes', N'jsalazar@coophuallaga.pe', 'sha256$b2c3d4e5f6a7', N'ACTIVO'),
(1, 3, '44556677', N'Luis', N'Tuanama Vela', N'ltuanama@coophuallaga.pe', 'sha256$c3d4e5f6a7b8', N'ACTIVO'),
(1, 4, '46778899', N'María', N'Ríos Del Águila', N'mrios@coophuallaga.pe', 'sha256$d4e5f6a7b8c9', N'ACTIVO'),
(2, 3, '48990011', N'Pedro', N'Chávez Vásquez', N'pchavez@selvaverde.pe', 'sha256$e5f6a7b8c9d0', N'ACTIVO');

-- 6. sector
INSERT INTO dbo.sector (organizacion_id, nombre, distrito) VALUES
(1, N'Sector Alto Huallaga', N'Juanjuí'),
(1, N'Sector Valle Pachiza', N'Pachiza'),
(2, N'Sector Bajo Mayo', N'Tarapoto');

-- 7. productor
INSERT INTO dbo.productor (organizacion_id, codigo_socio, dni, nombres, apellidos, fecha_afiliacion, estado) VALUES
(1, 'SOC-001', '01122334', N'Segundo', N'Pinedo Salas', '2022-04-15', N'ACTIVO'),
(1, 'SOC-002', '01233445', N'Elena', N'Shupingahua Flores', '2023-02-10', N'ACTIVO'),
(1, 'SOC-003', '01344556', N'Manuel', N'Cárdenas López', '2024-06-20', N'ACTIVO'),
(2, 'EXP-001', '01455667', N'Rosa', N'Arévalo Gómez', '2023-09-05', N'ACTIVO');

-- 8. parcela (P-005 sin visitas para probar LEFT JOIN en consultas)
INSERT INTO dbo.parcela (productor_id, sector_id, codigo, nombre, area_hectareas, latitud, longitud, estado) VALUES
(1, 1, 'P-001', N'Parcela El Mirador', 4.50, -7.1782500, -76.7279100, N'ACTIVA'),
(2, 1, 'P-002', N'Parcela Santa Rosa', 3.20, -7.1841200, -76.7315400, N'ACTIVA'),
(3, 2, 'P-003', N'Parcela Río Claro', 5.00, -7.2910300, -76.7748200, N'ACTIVA'),
(4, 3, 'P-004', N'Fundo Esperanza', 8.50, -6.4825100, -76.3601200, N'ACTIVA'),
(3, 2, 'P-005', N'Parcela Nueva Unión', 2.80, -7.3021500, -76.7811000, N'ACTIVA');

-- 9. cultivo
INSERT INTO dbo.cultivo (nombre, descripcion) VALUES
(N'Cacao', N'Cacao fino de aroma y clones productivos de la selva alta.'),
(N'Café', N'Café arábica de altura para exportación.'),
(N'Plátano', N'Plátano bellaco y seda asociado como sombra temporal.');

-- 10. parcela_cultivo
INSERT INTO dbo.parcela_cultivo (parcela_id, cultivo_id, variedad, area_sembrada, estado) VALUES
(1, 1, N'CCN-51', 4.00, N'ACTIVO'),
(2, 1, N'ICS-95', 3.00, N'ACTIVO'),
(3, 2, N'Caturra', 4.50, N'ACTIVO'),
(4, 1, N'CCN-51', 7.50, N'ACTIVO'),
(5, 3, N'Inguiri', 2.50, N'ACTIVO');

-- 11. campania
INSERT INTO dbo.campania (parcela_cultivo_id, nombre, fecha_inicio, fecha_fin, estado) VALUES
(1, N'Campaña Cacao 2026-I', '2026-01-15', '2026-07-30', N'FINALIZADA'),
(2, N'Campaña Cacao 2026-I', '2026-02-01', '2026-08-15', N'FINALIZADA'),
(3, N'Campaña Café 2026', '2026-03-01', '2026-11-30', N'EN_CURSO'),
(4, N'Campaña Exportación 2026', '2026-01-20', '2026-09-30', N'FINALIZADA');

-- 12. visita_tecnica (GUIDs fijos para referenciar desde tablas hijas)
DECLARE @v1 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111101';
DECLARE @v2 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111102';
DECLARE @v3 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111103';
DECLARE @v4 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111104';
DECLARE @v5 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111105';
DECLARE @v6 UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111106';

INSERT INTO dbo.visita_tecnica (visita_id, parcela_id, usuario_id, fecha_hora, estado_cultivo, observaciones, latitud, longitud, fecha_sincronizacion) VALUES
(@v1, 1, 3, '2026-08-10 08:30:00', N'Alerta fitosanitaria', N'Presencia de mazorcas con moniliasis en zona húmeda.', -7.1782600, -76.7279200, '2026-08-10 18:15:00'),
(@v2, 1, 3, '2026-09-12 09:00:00', N'En recuperación', N'Persiste foco leve de moniliasis tras primera poda.', -7.1782400, -76.7279000, '2026-09-12 17:40:00'),
(@v3, 2, 3, '2026-09-18 10:15:00', N'Moderado', N'Brote inicial de escoba de bruja en ramas superiores.', -7.1841100, -76.7315500, '2026-09-18 19:05:00'),
(@v4, 3, 3, '2026-10-05 07:45:00', N'Óptimo', N'Cafetal con buena floración; broca controlada.', -7.2910400, -76.7748100, '2026-10-05 16:30:00'),
(@v5, 4, 5, '2026-10-14 08:20:00', N'Alerta fitosanitaria', N'Alta humedad favorece mazorca negra en sector bajo.', -6.4825000, -76.3601100, '2026-10-14 15:10:00'),
(@v6, 1, 3, '2026-10-28 08:50:00', N'Estable', N'Verificación de recomendaciones y control de sombra.', -7.1782550, -76.7279150, NULL);

-- 13. plaga
INSERT INTO dbo.plaga (nombre_comun, tipo, descripcion) VALUES
(N'Moniliasis del cacao', N'ENFERMEDAD', N'Hongo Moniliophthora roreri que afecta las mazorcas de cacao.'),
(N'Escoba de bruja', N'ENFERMEDAD', N'Hongo Moniliophthora perniciosa que deforma brotes vegetativos.'),
(N'Broca del café', N'PLAGA', N'Insecto Hypothenemus hampei que perfora el grano de café.'),
(N'Mazorca negra', N'ENFERMEDAD', N'Oomiceto Phytophthora spp. asociado a exceso de humedad.');

-- 14. incidencia
DECLARE @i1 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222201';
DECLARE @i2 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222202';
DECLARE @i3 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222203';
DECLARE @i4 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222204';
DECLARE @i5 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222205';
DECLARE @i6 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222206';

INSERT INTO dbo.incidencia (incidencia_id, visita_id, plaga_id, porcentaje_incidencia, severidad, observaciones) VALUES
(@i1, @v1, 1, 24.50, 4, N'Foco concentrado en borde sur de la parcela.'),
(@i2, @v2, 1, 14.00, 3, N'Reincidencia en mazorcas nuevas tras lluvias intensas.'),
(@i3, @v3, 2, 12.75, 3, N'Brotes afectados en árboles de mayor edad.'),
(@i4, @v4, 3, 4.50, 1, N'Incidencia por debajo del umbral económico.'),
(@i5, @v5, 4, 28.00, 5, N'Riesgo crítico de propagación en zona baja.'),
(@i6, @v6, 1, 6.20, 2, N'Reducción progresiva luego de remoción semanal.');

-- 15. evidencia_foto
INSERT INTO dbo.evidencia_foto (visita_id, incidencia_id, ubicacion_archivo, fecha_captura, latitud, longitud) VALUES
(@v1, @i1, N's3://agro360-media/org1/p001/v1_monilia_01.jpg', '2026-08-10 08:35:00', -7.1782600, -76.7279200),
(@v2, @i2, N's3://agro360-media/org1/p001/v2_monilia_02.jpg', '2026-09-12 09:10:00', -7.1782400, -76.7279000),
(@v3, @i3, N's3://agro360-media/org1/p002/v3_escoba_01.jpg', '2026-09-18 10:22:00', -7.1841100, -76.7315500),
(@v5, @i5, N's3://agro360-media/org2/p004/v5_mazorca_01.jpg', '2026-10-14 08:30:00', -6.4825000, -76.3601100);

-- 16. recomendacion
INSERT INTO dbo.recomendacion (visita_id, descripcion, fecha_limite, estado, visita_verificacion_id, fecha_verificacion) VALUES
(@v1, N'Ejecutar remoción semanal de mazorcas enfermas y poda de ventilación.', '2026-08-25', N'CUMPLIDA', @v2, '2026-09-12'),
(@v2, N'Aplicar fungicida cúprico autorizado y abrir drenajes secundarios.', '2026-09-30', N'CUMPLIDA', @v6, '2026-10-28'),
(@v3, N'Podar brotes con escoba de bruja y aplicar pasta cicatrizante.', '2026-10-10', N'PENDIENTE', NULL, NULL),
(@v5, N'Aplicar control preventivo contra Phytophthora y regular sombra.', '2026-10-25', N'PENDIENTE', NULL, NULL);

-- 17. producto
INSERT INTO dbo.producto (nombre_comercial, ingrediente_activo, tipo, periodo_carencia_dias) VALUES
(N'Cobrex 50 WP', N'Oxicloruro de cobre', N'FUNGICIDA', 15),
(N'BioTricho Agro', N'Trichoderma harzianum', N'BIOCONTROLADOR', 0),
(N'Beauveria Plus', N'Beauveria bassiana', N'BIOINSECTICIDA', 3);

-- 18. aplicacion
INSERT INTO dbo.aplicacion (visita_id, parcela_cultivo_id, producto_id, responsable_id, fecha_hora, dosis, unidad_dosis, equipo, motivo, aplicador, periodo_carencia_aplicado_dias) VALUES
(@v1, 1, 1, 3, '2026-08-12 07:00:00', 2.50, N'kg/ha', N'Mochila motorizada', N'Control de moniliasis', N'Segundo Pinedo', 15),
(@v2, 1, 2, 3, '2026-09-14 07:30:00', 1.20, N'kg/ha', N'Mochila manual 20L', N'Protección biológica post-poda', N'Segundo Pinedo', 0),
(@v4, 3, 3, 3, '2026-10-06 06:45:00', 0.80, N'L/ha', N'Mochila manual 20L', N'Control preventivo de broca', N'Manuel Cárdenas', 3),
(@v5, 4, 1, 5, '2026-10-15 07:15:00', 3.00, N'kg/ha', N'Aspersora motorizada', N'Control de mazorca negra', N'Equipo Fitosanitario Fundo', 15);

-- 19. cosecha
INSERT INTO dbo.cosecha (campania_id, usuario_id, fecha, cantidad_kg) VALUES
(1, 4, '2026-06-20', 1800.00),
(1, 4, '2026-07-15', 1400.00),
(2, 4, '2026-08-05', 1100.00),
(3, 4, '2026-10-20', 950.00),
(4, 5, '2026-09-10', 3200.00);

-- 20. lote
INSERT INTO dbo.lote (organizacion_id, codigo, fecha_conformacion, destino, estado) VALUES
(1, 'LOT-2026-001', '2026-07-25', N'Exportación Europa - Puerto Callao', N'DESPACHADO'),
(1, 'LOT-2026-002', '2026-08-20', N'Planta de Procesamiento Lima', N'CONFORMADO'),
(2, 'LOT-SV-001', '2026-09-22', N'Exportación EE.UU. - Puerto Callao', N'CONFORMADO');

-- 21. lote_cosecha (la cosecha 3 deja 300 kg disponibles para pruebas de SP y trigger)
INSERT INTO dbo.lote_cosecha (lote_id, cosecha_id, cantidad_asignada_kg) VALUES
(1, 1, 1800.00),
(1, 2, 1000.00),
(2, 2, 400.00),
(2, 3, 800.00),
(3, 5, 3000.00);

-- 22. certificacion
INSERT INTO dbo.certificacion (nombre, descripcion) VALUES
(N'GLOBALG.A.P.', N'Estándar internacional de Buenas Prácticas Agrícolas.'),
(N'Orgánica USDA/UE', N'Certificación de producción agrícola sin agroquímicos de síntesis.'),
(N'Fairtrade', N'Certificación de comercio justo para cooperativas agrarias.');

-- 23. parcela_certificacion
INSERT INTO dbo.parcela_certificacion (parcela_id, certificacion_id, numero_certificado, fecha_inicio, fecha_vencimiento, estado) VALUES
(1, 1, 'GGN-406306100001', '2026-01-01', '2026-12-31', N'VIGENTE'),
(1, 3, 'FT-PE-2026-001', '2026-02-01', '2027-01-31', N'VIGENTE'),
(2, 2, 'ORG-SM-2026-014', '2026-03-01', '2027-02-28', N'VIGENTE'),
(4, 1, 'GGN-406306100088', '2025-01-01', '2025-12-31', N'VENCIDA');
GO