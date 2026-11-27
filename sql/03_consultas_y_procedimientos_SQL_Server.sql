USE Agro360;
GO

/* ============================================================================
   PARTE 1: 15 CONSULTAS RELACIONADAS CON LAS HISTORIAS DE USUARIO
   ============================================================================ */

-- Q01. Productores activos por organizacion (HU06)
SELECT o.razon_social, p.codigo_socio, p.nombres, p.apellidos, p.fecha_afiliacion
FROM dbo.productor p
JOIN dbo.organizacion o ON o.organizacion_id = p.organizacion_id
WHERE p.estado = N'ACTIVO'
ORDER BY o.razon_social, p.codigo_socio;

-- Q02. Parcelas activas agrupadas por sector y distrito (HU24)
SELECT s.nombre AS sector, s.distrito, p.codigo, p.nombre AS parcela, p.area_hectareas
FROM dbo.parcela p
JOIN dbo.sector s ON s.sector_id = p.sector_id
WHERE p.estado = N'ACTIVA'
ORDER BY s.nombre, p.codigo;

-- Q03. Historial de visitas tecnicas con tecnico responsable (HU14)
SELECT v.fecha_hora, p.codigo AS parcela, u.nombres + N' ' + u.apellidos AS tecnico, v.estado_cultivo
FROM dbo.visita_tecnica v
JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
JOIN dbo.usuario u ON u.usuario_id = v.usuario_id
ORDER BY v.fecha_hora DESC;

-- Q04. Total de visitas por parcela, incluyendo parcelas sin visitas (HU14)
SELECT p.codigo, p.nombre, COUNT(v.visita_id) AS total_visitas
FROM dbo.parcela p
LEFT JOIN dbo.visita_tecnica v ON v.parcela_id = p.parcela_id
GROUP BY p.parcela_id, p.codigo, p.nombre
ORDER BY total_visitas DESC, p.codigo;

-- Q05. Incidencias fitosanitarias de severidad alta (>= 3) (HU11, HU25)
SELECT p.codigo AS parcela, pl.nombre_comun, i.porcentaje_incidencia, i.severidad, v.fecha_hora
FROM dbo.incidencia i
JOIN dbo.visita_tecnica v ON v.visita_id = i.visita_id
JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
JOIN dbo.plaga pl ON pl.plaga_id = i.plaga_id
WHERE i.severidad >= 3
ORDER BY i.severidad DESC, i.porcentaje_incidencia DESC;

-- Q06. Detalle de plagas y enfermedades detectadas por visita (HU11)
SELECT v.fecha_hora, p.codigo AS parcela, pl.nombre_comun, pl.tipo, i.porcentaje_incidencia
FROM dbo.incidencia i
JOIN dbo.plaga pl ON pl.plaga_id = i.plaga_id
JOIN dbo.visita_tecnica v ON v.visita_id = i.visita_id
JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
ORDER BY v.fecha_hora;

-- Q07. Reincidencia de una misma plaga en una parcela con HAVING (HU25)
SELECT p.codigo AS parcela, pl.nombre_comun, COUNT(*) AS numero_registros,
       CAST(AVG(i.porcentaje_incidencia) AS DECIMAL(5,2)) AS promedio_incidencia
FROM dbo.incidencia i
JOIN dbo.visita_tecnica v ON v.visita_id = i.visita_id
JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
JOIN dbo.plaga pl ON pl.plaga_id = i.plaga_id
GROUP BY p.parcela_id, p.codigo, pl.plaga_id, pl.nombre_comun
HAVING COUNT(*) >= 2
ORDER BY numero_registros DESC;

-- Q08. Visita tecnica mas reciente por parcela mediante subconsulta correlacionada (HU14)
SELECT p.codigo, p.nombre, v.fecha_hora AS ultima_visita, v.estado_cultivo
FROM dbo.parcela p
JOIN dbo.visita_tecnica v ON v.parcela_id = p.parcela_id
WHERE v.fecha_hora = (
    SELECT MAX(v2.fecha_hora)
    FROM dbo.visita_tecnica v2
    WHERE v2.parcela_id = p.parcela_id
)
ORDER BY p.codigo;

-- Q09. Recomendaciones tecnicas pendientes de verificacion (HU13)
SELECT p.codigo AS parcela, r.descripcion, r.fecha_limite, r.estado
FROM dbo.recomendacion r
JOIN dbo.visita_tecnica v ON v.visita_id = r.visita_id
JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
WHERE r.estado = N'PENDIENTE'
ORDER BY r.fecha_limite;

-- Q10. Aplicaciones fitosanitarias con producto, dosis y periodo de carencia (HU23)
SELECT p.codigo AS parcela, a.fecha_hora, pr.nombre_comercial, pr.ingrediente_activo,
       a.dosis, a.unidad_dosis, a.aplicador, a.periodo_carencia_aplicado_dias
FROM dbo.aplicacion a
JOIN dbo.parcela_cultivo pc ON pc.parcela_cultivo_id = a.parcela_cultivo_id
JOIN dbo.parcela p ON p.parcela_id = pc.parcela_id
JOIN dbo.producto pr ON pr.producto_id = a.producto_id
ORDER BY a.fecha_hora DESC;

-- Q11. Produccion total cosechada por cultivo (HU19)
SELECT c.nombre AS cultivo, COUNT(co.cosecha_id) AS total_cosechas,
       SUM(co.cantidad_kg) AS kilogramos_totales
FROM dbo.cosecha co
JOIN dbo.campania ca ON ca.campania_id = co.campania_id
JOIN dbo.parcela_cultivo pc ON pc.parcela_cultivo_id = ca.parcela_cultivo_id
JOIN dbo.cultivo c ON c.cultivo_id = pc.cultivo_id
GROUP BY c.nombre
ORDER BY kilogramos_totales DESC;

-- Q12. Produccion total por organizacion (HU19)
SELECT o.razon_social, COUNT(co.cosecha_id) AS cosechas, SUM(co.cantidad_kg) AS kg_producidos
FROM dbo.cosecha co
JOIN dbo.campania ca ON ca.campania_id = co.campania_id
JOIN dbo.parcela_cultivo pc ON pc.parcela_cultivo_id = ca.parcela_cultivo_id
JOIN dbo.parcela p ON p.parcela_id = pc.parcela_id
JOIN dbo.productor pr ON pr.productor_id = p.productor_id
JOIN dbo.organizacion o ON o.organizacion_id = pr.organizacion_id
GROUP BY o.organizacion_id, o.razon_social
ORDER BY kg_producidos DESC;

-- Q13. Trazabilidad completa de lote hacia cosechas, parcelas y productores (HU21)
SELECT l.codigo AS lote, lc.cantidad_asignada_kg, co.fecha AS fecha_cosecha,
       p.codigo AS parcela, cu.nombre AS cultivo, pr.codigo_socio
FROM dbo.lote_cosecha lc
JOIN dbo.lote l ON l.lote_id = lc.lote_id
JOIN dbo.cosecha co ON co.cosecha_id = lc.cosecha_id
JOIN dbo.campania ca ON ca.campania_id = co.campania_id
JOIN dbo.parcela_cultivo pc ON pc.parcela_cultivo_id = ca.parcela_cultivo_id
JOIN dbo.cultivo cu ON cu.cultivo_id = pc.cultivo_id
JOIN dbo.parcela p ON p.parcela_id = pc.parcela_id
JOIN dbo.productor pr ON pr.productor_id = p.productor_id
ORDER BY l.codigo, co.fecha;

-- Q14. Certificaciones vigentes a fecha de corte (HU22)
DECLARE @fecha_corte DATE = '2026-11-25';
SELECT p.codigo AS parcela, c.nombre AS certificacion, pc.numero_certificado, pc.fecha_vencimiento
FROM dbo.parcela_certificacion pc
JOIN dbo.parcela p ON p.parcela_id = pc.parcela_id
JOIN dbo.certificacion c ON c.certificacion_id = pc.certificacion_id
WHERE pc.estado = N'VIGENTE'
  AND pc.fecha_inicio <= @fecha_corte
  AND pc.fecha_vencimiento >= @fecha_corte
ORDER BY pc.fecha_vencimiento;

-- Q15. Consumo de usuarios y parcelas frente al limite del plan contratado (HU03, HU07)
SELECT o.razon_social, ps.nombre AS plan_actual,
       (SELECT COUNT(*) FROM dbo.usuario u
        WHERE u.organizacion_id = o.organizacion_id AND u.estado = N'ACTIVO') AS usuarios_activos,
       ps.max_usuarios,
       (SELECT COUNT(*) FROM dbo.parcela p
        JOIN dbo.productor pr ON pr.productor_id = p.productor_id
        WHERE pr.organizacion_id = o.organizacion_id AND p.estado = N'ACTIVA') AS parcelas_activas,
       ps.max_parcelas
FROM dbo.suscripcion s
JOIN dbo.organizacion o ON o.organizacion_id = s.organizacion_id
JOIN dbo.plan_suscripcion ps ON ps.plan_id = s.plan_id
WHERE s.estado = N'ACTIVA';
GO

/* ============================================================================
   PARTE 2: FUNCION ESCALAR, PROCEDIMIENTOS ALMACENADOS Y TRIGGER DE CONTROL
   ============================================================================ */

-- 1. Funcion escalar: kilogramos disponibles de una cosecha para asignar a lotes
CREATE OR ALTER FUNCTION dbo.fn_kg_disponibles_cosecha (@cosecha_id INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @total_kg DECIMAL(12,2);
    DECLARE @asignado_kg DECIMAL(12,2);

    SELECT @total_kg = cantidad_kg
    FROM dbo.cosecha
    WHERE cosecha_id = @cosecha_id;

    SELECT @asignado_kg = ISNULL(SUM(cantidad_asignada_kg), 0)
    FROM dbo.lote_cosecha
    WHERE cosecha_id = @cosecha_id;

    RETURN ISNULL(@total_kg, 0) - @asignado_kg;
END;
GO

-- 2. Procedimiento almacenado con HAVING, subconsulta y manejo de errores (TRY/CATCH)
--    Detecta plagas reincidentes por parcela y compara su promedio contra el promedio organizacional
CREATE OR ALTER PROCEDURE dbo.usp_analisis_reincidencia_plagas
    @organizacion_id INT,
    @min_incidencias INT = 2
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.organizacion WHERE organizacion_id = @organizacion_id)
            THROW 50001, N'Error: la organizacion especificada no existe.', 1;

        IF @min_incidencias < 1
            THROW 50002, N'Error: el umbral minimo de incidencias debe ser mayor o igual a 1.', 1;

        SELECT
            p.codigo AS parcela,
            pl.nombre_comun AS plaga,
            COUNT(*) AS total_detecciones,
            CAST(AVG(i.porcentaje_incidencia) AS DECIMAL(5,2)) AS promedio_parcela,
            CAST((
                SELECT AVG(i2.porcentaje_incidencia)
                FROM dbo.incidencia i2
                JOIN dbo.visita_tecnica v2 ON v2.visita_id = i2.visita_id
                JOIN dbo.parcela p2 ON p2.parcela_id = v2.parcela_id
                JOIN dbo.productor pr2 ON pr2.productor_id = p2.productor_id
                WHERE pr2.organizacion_id = @organizacion_id
            ) AS DECIMAL(5,2)) AS promedio_organizacion,
            CASE
                WHEN AVG(i.porcentaje_incidencia) > (
                    SELECT AVG(i2.porcentaje_incidencia)
                    FROM dbo.incidencia i2
                    JOIN dbo.visita_tecnica v2 ON v2.visita_id = i2.visita_id
                    JOIN dbo.parcela p2 ON p2.parcela_id = v2.parcela_id
                    JOIN dbo.productor pr2 ON pr2.productor_id = p2.productor_id
                    WHERE pr2.organizacion_id = @organizacion_id
                ) THEN N'PRIORIDAD CRITICA'
                ELSE N'SEGUIMIENTO REGULAR'
            END AS nivel_atencion
        FROM dbo.incidencia i
        JOIN dbo.visita_tecnica v ON v.visita_id = i.visita_id
        JOIN dbo.parcela p ON p.parcela_id = v.parcela_id
        JOIN dbo.productor pr ON pr.productor_id = p.productor_id
        JOIN dbo.plaga pl ON pl.plaga_id = i.plaga_id
        WHERE pr.organizacion_id = @organizacion_id
        GROUP BY p.parcela_id, p.codigo, pl.plaga_id, pl.nombre_comun
        HAVING COUNT(*) >= @min_incidencias
        ORDER BY promedio_parcela DESC;
    END TRY
    BEGIN CATCH
        SELECT
            ERROR_NUMBER() AS codigo_error,
            ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO

-- 3. Procedimiento almacenado de reporte con CURSOR, IF-ELSE y manejo de errores (TRY/CATCH)
CREATE OR ALTER PROCEDURE dbo.usp_reporte_lotes_cursor
    @organizacion_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @lote_id INT;
    DECLARE @codigo VARCHAR(30);
    DECLARE @estado NVARCHAR(20);
    DECLARE @total_kg DECIMAL(12,2);
    DECLARE @clasificacion NVARCHAR(40);
    DECLARE @acumulado_org DECIMAL(12,2) = 0;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.organizacion WHERE organizacion_id = @organizacion_id)
            THROW 50003, N'Error: la organizacion indicada no se encuentra registrada.', 1;

        DECLARE cur_lotes CURSOR LOCAL FAST_FORWARD FOR
            SELECT l.lote_id, l.codigo, l.estado, ISNULL(SUM(lc.cantidad_asignada_kg), 0)
            FROM dbo.lote l
            LEFT JOIN dbo.lote_cosecha lc ON lc.lote_id = l.lote_id
            WHERE l.organizacion_id = @organizacion_id
            GROUP BY l.lote_id, l.codigo, l.estado
            ORDER BY l.codigo;

        PRINT N'=== REPORTE DE LOTES - ORGANIZACION ID ' + CAST(@organizacion_id AS NVARCHAR(10)) + N' ===';

        OPEN cur_lotes;
        FETCH NEXT FROM cur_lotes INTO @lote_id, @codigo, @estado, @total_kg;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @total_kg = 0
                SET @clasificacion = N'SIN APORTES DE COSECHA';
            ELSE IF @total_kg >= 2000
                SET @clasificacion = N'LOTE DE EXPORTACION COMPLETO';
            ELSE
                SET @clasificacion = N'LOTE EN CONFORMACION';

            SET @acumulado_org = @acumulado_org + @total_kg;

            PRINT N'Lote: ' + @codigo
                + N' | Estado: ' + @estado
                + N' | Total kg: ' + CAST(@total_kg AS NVARCHAR(20))
                + N' | Clasificacion: ' + @clasificacion;

            FETCH NEXT FROM cur_lotes INTO @lote_id, @codigo, @estado, @total_kg;
        END;

        CLOSE cur_lotes;
        DEALLOCATE cur_lotes;

        PRINT N'Total acumulado en lotes de la organizacion: ' + CAST(@acumulado_org AS NVARCHAR(20)) + N' kg.';
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_lotes') >= 0
        BEGIN
            CLOSE cur_lotes;
            DEALLOCATE cur_lotes;
        END;
        SELECT
            ERROR_NUMBER() AS codigo_error,
            ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO

-- 4. Trigger de control sobre lote_cosecha:
--    Impide asignar mas kg que la cosecha disponible y bloquea cruces entre organizaciones distintas
CREATE OR ALTER TRIGGER dbo.tr_lote_cosecha_control
ON dbo.lote_cosecha
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Validar pertenencia a la misma organizacion
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.lote l ON l.lote_id = i.lote_id
        JOIN dbo.cosecha co ON co.cosecha_id = i.cosecha_id
        JOIN dbo.campania ca ON ca.campania_id = co.campania_id
        JOIN dbo.parcela_cultivo pc ON pc.parcela_cultivo_id = ca.parcela_cultivo_id
        JOIN dbo.parcela p ON p.parcela_id = pc.parcela_id
        JOIN dbo.productor pr ON pr.productor_id = p.productor_id
        WHERE l.organizacion_id <> pr.organizacion_id
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50010, N'Control de integridad: no se puede asignar una cosecha a un lote de otra organizacion.', 1;
    END;

    -- Validar que la suma asignada no exceda la cantidad cosechada
    IF EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT cosecha_id FROM inserted) af
        JOIN dbo.cosecha co ON co.cosecha_id = af.cosecha_id
        JOIN dbo.lote_cosecha lc ON lc.cosecha_id = co.cosecha_id
        GROUP BY co.cosecha_id, co.cantidad_kg
        HAVING SUM(lc.cantidad_asignada_kg) > co.cantidad_kg
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50011, N'Control de integridad: la cantidad asignada supera el saldo disponible de la cosecha.', 1;
    END;
END;
GO

/* ============================================================================
   PARTE 3: BLOQUE DE PRUEBAS DE OBJETOS PROGRAMADOS (PARA CAPTURAS)
   ============================================================================ */

-- Prueba 1: Funcion escalar (cosecha 3 tiene 1100 kg y 800 asignados -> debe devolver 300.00)
SELECT cosecha_id, cantidad_kg, dbo.fn_kg_disponibles_cosecha(cosecha_id) AS kg_disponibles
FROM dbo.cosecha;

-- Prueba 2: Procedimiento con HAVING, subconsulta y TRY/CATCH (caso exitoso y caso de error controlado)
EXEC dbo.usp_analisis_reincidencia_plagas @organizacion_id = 1, @min_incidencias = 2;
EXEC dbo.usp_analisis_reincidencia_plagas @organizacion_id = 999, @min_incidencias = 2;

-- Prueba 3: Procedimiento con cursor, IF-ELSE y TRY/CATCH (revisar pestaña Mensajes)
EXEC dbo.usp_reporte_lotes_cursor @organizacion_id = 1;

-- Prueba 4: Trigger de control (intento de exceder los 300 kg disponibles de la cosecha 3 -> bloqueado)
BEGIN TRY
    INSERT INTO dbo.lote_cosecha (lote_id, cosecha_id, cantidad_asignada_kg)
    VALUES (1, 3, 500.00);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS codigo_error, ERROR_MESSAGE() AS mensaje_bloqueo_trigger;
END CATCH;
GO