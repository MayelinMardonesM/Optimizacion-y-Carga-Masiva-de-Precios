--+-+-+++-+-+-+-+-+-+-+-+-+-+-+-+-++-+--++-+-+-+-+-+-+-----
--+-+-+-+-+-}-+-}-+-}-+-+-+-+-}-+-+}-+-+-}-}-+-}-++-}-+-+-}
--                 TABLA ZVLD                            --
--+-+-+++-+-+-+-+-+-+-+-+-+-+-+-+-++-+--++-+-+-+-+-+-+-----
--+-+-+-+-+-}-+-}-+-}-+-+-+-+-}-+-+}-+-+-}-}-+-}-++-}-+-+-}

select * from reds_comercial.ZVLD;
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

--- CON LA COLUMA DE FIN DE VIGENCIA-------------

select
----columnas-------------------------------------------------------
    TO_CHAR(desde,'YYYYMMDD') AS periodo_inicial,
    TO_CHAR(hasta,'YYYYMMDD') AS periodo_final,
    condicion,
    tabla,
    centro_atencion,
    catalogo_prestacion,
    prestacion,
    clase_facturacion,
    tipo_paciente,
    lista_precios,
    valor AS valor_prestacion,
    unidad_descuento,
    cantidad_base,
    ------- Crea fila condicion de VIGENTE/NO VIGENTE -----------------
    CASE 
        WHEN hasta = DATE '9999-12-31' THEN 'SI'
        ELSE 'NO'
    END AS vigente
    ------ De donde es la tabla comercial ------------------------------
FROM reds_comercial.zvld
-- filtros------
WHERE prestacion = '2882'
  AND tabla  = 'A946'
  AND centro_atencion = 'CACSCA'
  AND vigente = 'NO'
  AND prestacion = '2882'
  AND lista_precios ='LCOL02';


------ SIN  LA COLUMA DE FIN DE VIGENCIA  ---------------------
------------------------------------------------------
-----------------------------------------------------------
-----------------------------------------------------------------

SELECT
    TO_CHAR(desde,'YYYYMMDD') AS periodo,
    condicion,
    tabla,
    --centro_sanitario,
    centro_atencion,
    --origen_atencion,
    --clase_episodio,
    --tipo_cama,
    --convenio_tradicional,
    catalogo_prestacion,
    prestacion,
    clase_facturacion,
    tipo_paciente,
    lista_precios,
    valor as Valor_prestacion,
    unidad_descuento,
    cantidad_base
FROM reds_comercial.zvld
WHERE desde >= DATE '2025-03-01'
  AND desde <  DATE '2026-05-07'
  AND lista_precios = 'LFBE03'
  AND centro_atencion  = 'CACSCA'
  --AND prestacion  = '281'
  and clase_facturacion = '30'
GROUP BY
    TO_CHAR(desde,'YYYYMMDD'),
    condicion,
    tabla,
    --centro_sanitario,
    centro_atencion,
    --origen_atencion,
    --clase_episodio,
    --tipo_cama,
    --convenio_tradicional,
    catalogo_prestacion,
    prestacion,
    clase_facturacion,
    tipo_paciente,
    lista_precios,
    valor,
    unidad_descuento,
    cantidad_base;

-----

SELECT
    TO_CHAR(desde,'YYYYMMDD') AS periodo,
    condicion,
    tabla,
    centro_atencion,
    catalogo_prestacion,
    prestacion,
    clase_facturacion,
    tipo_paciente,
    lista_precios,
    valor AS valor_prestacion,
    unidad_descuento,
    cantidad_base,
    COUNT(*) OVER () AS total_registros
FROM reds_comercial.zvld
WHERE desde >= DATE '2025-03-01'
  AND desde <  DATE '2026-05-07'
  AND lista_precios = 'LFBE03'
  --AND centro_atencion = 'CACSCA'
  --AND clase_facturacion = '30'
  --and unidad_descuento = ''
GROUP BY
    TO_CHAR(desde,'YYYYMMDD'),
    condicion,
    tabla,
    centro_atencion,
    catalogo_prestacion,
    prestacion,
    clase_facturacion,
    tipo_paciente,
    lista_precios,
    valor,
    unidad_descuento,
    cantidad_base;







-----------------------------------------------------------
----------------------------------------------------------------
--------------------------------------------------------------------------------


------ Con la columna de vigente o no vigente------------- bueno

SELECT
    z.desde                         AS periodo,
    EXTRACT(YEAR FROM z.desde)      AS año,
    z.condicion,
    z.hasta,
    z.tabla,
    z.centro_atencion,
    z.catalogo_prestacion,
    z.prestacion,
    z.clase_facturacion,
    z.tipo_paciente,
    z.lista_precios,
    z.valor                         AS valor_prestacion,
    z.unidad_descuento,
    z.cantidad_base,
    z.convenio_tradicional,
    COUNT(*) OVER ()                AS total_registros,
    CASE
        WHEN z.hasta = '9999-12-31'::DATE THEN 'SI'
        ELSE 'NO'
    END                             AS vigente
FROM reds_comercial.zvld z
CROSS JOIN (
    SELECT
        'SI'::TEXT          AS ver_vigente,
        '2017-01-01'::DATE  AS fecha_desde,
        '2026-03-25'::DATE  AS fecha_hasta
) AS p 
WHERE 1=1
and z.prestacion = '281'
and Z.tabla = 'A946'
--and z.convenio_tradicional IN ('LES001', 'LES003', 'LES006')
and lista_precios IN ('LFBE03')
  AND (
    (p.ver_vigente = 'SI' AND z.hasta = '9999-12-31'::DATE)
    OR
    (p.ver_vigente = 'NO' AND z.hasta <> '9999-12-31'::DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    OR
    (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
  );







---------- considera los NULL de las columnas

  SELECT
    z.desde                         AS periodo,
    EXTRACT(YEAR FROM z.desde)      AS año,
    z.condicion,
    z.hasta,
    z.tabla,
    z.centro_atencion,
    z.catalogo_prestacion,
    z.clase_episodio,
    z.prestacion,
    z.clase_facturacion,
    z.tipo_paciente,
    z.lista_precios,
    z.valor                         AS valor_prestacion,
    z.unidad_descuento,
    z.cantidad_base,
    z.convenio_tradicional,
    COUNT(*) OVER ()                AS total_registros,
    CASE
        WHEN z.hasta = '9999-12-31'::DATE THEN 'SI'
        ELSE 'NO'
    END                             AS vigente
FROM reds_comercial.zvld z
CROSS JOIN (
    SELECT
        'SI'::TEXT          AS ver_vigente,
        '2017-01-01'::DATE  AS fecha_desde,
        '2026-05-25'::DATE  AS fecha_hasta
) AS p
WHERE 1=1
  and hasta >= DATE '2026-06-11'
  --AND z.prestacion in ('1004')
  --and z.tabla = 'A899'
--and centro_atencion = 'CAHOSMAR'
--and lista_precios IN ('LCON01','LCON02','LCON03', 'LCON04', 'LCON05', 'LCON06', 'LCON07', 'LCON08', 'LCON09', 'LCON10','LCON11') 
--and valor_prestacion = '706941'
 --AND z.año = '2026'
 --and convenio_tradicional = 'CB0004'
  --AND (z.clase_facturacion IS NULL OR z.clase_facturacion = '')
  --AND (z.prestacion IS NULL OR z.prestacion = '')
  AND (
    (p.ver_vigente = 'SI' AND z.hasta = '9999-12-31'::DATE)
    OR
    (p.ver_vigente = 'NO' AND z.hasta <> '9999-12-31'::DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    OR
    (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
  );


--------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------
  
  --- GEMINI
  
  
SELECT
    z.desde                         AS periodo,
    EXTRACT(YEAR FROM z.desde)      AS año,
    z.condicion,
    z.hasta,
    z.tabla,
    z.centro_atencion,
    z.catalogo_prestacion,
    z.clase_episodio,
    z.prestacion,
    z.clase_facturacion,
    z.tipo_paciente,
    z.lista_precios,
    z.valor                         AS valor_prestacion,
    z.unidad_descuento,
    z.cantidad_base,
    z.convenio_tradicional,
    COUNT(*) OVER ()                AS total_registros,
    
    -- CAMBIO 1: La columna que te dice SI/NO ahora evalúa tu nueva regla
    CASE
        WHEN z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE THEN 'SI'
        ELSE 'NO'
    END                             AS vigente
FROM reds_comercial.zvld z
CROSS JOIN (
    SELECT
        'TODOS'::TEXT          AS ver_vigente,
        '2010-01-01'::DATE  AS fecha_desde,
        '2026-06-25'::DATE  AS fecha_hasta
) AS p
WHERE 1=1
  -- Puedes dejar filtros específicos comentados o usarlos si los necesitas
  -- AND z.prestacion in ('1004')
  -- and z.tabla = 'A899'
  AND (
    -- CAMBIO 2: Escenario "SI" - Trae los del 9999 O los que vencen de hoy en adelante
    (p.ver_vigente = 'SI' AND (z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE))
    
    OR
    -- CAMBIO 3: Escenario "NO" (Históricos) - Trae los que ya vencieron (hasta menor a hoy)
    (p.ver_vigente = 'NO' AND z.hasta < CURRENT_DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    
    OR
    -- CAMBIO 4: Escenario "TODOS" - Mezcla todo
    (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
  );
    
    

    
    
    -------------
    ---- Bueno final gemini -----------------------
    
    
    
    
SELECT
    z.desde                         AS periodo,
    EXTRACT(YEAR FROM z.desde)      AS año,
    z.condicion,
    z.hasta,
    z.tabla,
    z.centro_atencion,
    z.catalogo_prestacion,
    z.clase_episodio,
    z.prestacion,
    z.clase_facturacion,
    z.tipo_paciente,
    z.lista_precios,
    z.valor                         AS valor_prestacion,
    z.unidad_descuento,
    z.cantidad_base,
    z.convenio_tradicional,   
    -- Totales generales
    COUNT(*) OVER ()                AS total_registros,    
    -- NUEVO: Suma total de los que están VIGENTES (SI)
    SUM(
        CASE 
            WHEN z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE THEN 1 
            ELSE 0 
        END
    ) OVER ()                       AS total_vigentes_si,    
    -- NUEVO: Suma total de los HISTÓRICOS (NO)
    SUM(
        CASE 
            WHEN z.hasta < CURRENT_DATE AND z.hasta <> '9999-12-31'::DATE THEN 1 
            ELSE 0 
        END
    ) OVER ()                       AS total_vigentes_no,    
    -- La columna que te dice SI/NO fila por fila
    CASE
        WHEN z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE THEN 'SI'
        ELSE 'NO'
    END                             AS vigente
FROM reds_comercial.zvld z
CROSS JOIN (
    SELECT
        'TODOS'::TEXT       AS ver_vigente,
        '2010-01-01'::DATE  AS fecha_desde,
        '2026-06-25'::DATE  AS fecha_hasta
) AS p
WHERE 1=1
  -- Puedes dejar filtros específicos comentados o usarlos si los necesitas
  AND z.prestacion in ('130')
   and z.tabla = 'A935'
   --and z.lista_precios = 'LPAR02'
  AND (
    -- Escenario "SI" - Trae los del 9999 O los que vencen de hoy en adelante
    (p.ver_vigente = 'SI' AND (z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE))
    
    OR
    -- Escenario "NO" (Históricos) - Trae los que ya vencieron (hasta menor a hoy)
    (p.ver_vigente = 'NO' AND z.hasta < CURRENT_DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    
    OR
    -- Escenario "TODOS" - Mezcla todo
    (p.ver_vigente = 'TODOS' AND (
        (z.hasta = '9999-12-31'::DATE OR z.hasta >= CURRENT_DATE) 
        OR 
        (z.hasta < CURRENT_DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    ))
  );
    
    -----
    
SELECT 
    z.*,
    COUNT(*) OVER() AS total_filas
FROM reds_comercial.zvld z;
    -------------------------
----------------------------------------------
----- REPORTE INCIAL DE LO QUE HAY ------------
------ Consulta para ver las cantidad de valores unicos de las columnas (N)---
-----------------------------------------------

WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2018-01-01'::DATE AS fecha_desde,
        '2026-03-25'::DATE AS fecha_hasta
),
universo_filtrado AS (
    -- Aquí aplicamos los mismos filtros de tu consulta original
    SELECT z.*
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE (
        (p.ver_vigente = 'SI' AND z.hasta = '9999-12-31'::DATE)
        OR
        (p.ver_vigente = 'NO' AND z.hasta <> '9999-12-31'::DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
        OR
        (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
    )
)
SELECT 
    'condicion' AS columna, COUNT(DISTINCT condicion) AS valores_unicos, COUNT(*) AS total_filas FROM universo_filtrado
UNION ALL
SELECT 'tabla', COUNT(DISTINCT tabla), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'centro_atencion', COUNT(DISTINCT centro_atencion), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'catalogo_prestacion', COUNT(DISTINCT catalogo_prestacion), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'prestacion', COUNT(DISTINCT prestacion), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'clase_facturacion', COUNT(DISTINCT clase_facturacion), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'tipo_paciente', COUNT(DISTINCT tipo_paciente), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'lista_precios', COUNT(DISTINCT lista_precios), COUNT(*) FROM universo_filtrado
UNION ALL
SELECT 'convenio_tradicional', COUNT(DISTINCT convenio_tradicional), COUNT(*) FROM universo_filtrado;



------ Consulta para ver las cantidad de valores unicos de las columnas (En absolutos)---
----- Muestra los valores unicos--------------------------------------

WITH parametros AS (
    SELECT
        'TODOS'::TEXT         AS ver_vigente,
        '2018-01-01'::DATE AS fecha_desde,
        '2026-03-25'::DATE AS fecha_hasta
),
universo_filtrado AS (
    SELECT z.*
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE (
        (p.ver_vigente = 'SI' AND z.hasta = '9999-12-31'::DATE)
        OR
        (p.ver_vigente = 'NO' AND z.hasta <> '9999-12-31'::DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
        OR
        (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
    )
)
-- Reporte Unificado de Valores Únicos
SELECT 'TABLA' AS columna, tabla AS valor, COUNT(*) AS frecuencia FROM universo_filtrado GROUP BY 1, 2
UNION ALL
SELECT 'CENTRO_ATENCION', centro_atencion, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
UNION ALL
SELECT 'LISTA_PRECIOS', lista_precios, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
UNION ALL
--SELECT 'PRESTACION', prestacion, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
--UNION ALL
SELECT 'CLASE_FACTURACION', clase_facturacion, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
UNION ALL
SELECT 'TIPO_PACIENTE', tipo_paciente, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
UNION ALL
SELECT 'CONVENIO_TRADICIONAL', convenio_tradicional, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
UNION ALL
SELECT 'CONDICION', condicion, COUNT(*) FROM universo_filtrado GROUP BY 1, 2
ORDER BY columna ASC, frecuencia DESC;


----- RANKING DE LA PRESTACION CON MAYOR PRECIO 
-- VOLUMEN = CANTIDAD DE VECES QUE APARECE EA PRESTACION EN ALGUNA TABLA
-- VALOR_TOTAL= SUMA DE LAS PRESTACIONES QUE APARECE (MONTO)EN ALGUNA TABLA
-- % DEL TOTAL= DEL VALOR TOTAL SACA EL % DESDE TOTAL 

WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2018-01-01'::DATE AS fecha_desde,
        '2026-03-25'::DATE AS fecha_hasta
),
universo_filtrado AS (
    SELECT z.prestacion,
           z.valor
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE
        z.lista_precios = 'LCOL30'
        AND (
            (p.ver_vigente = 'SI'    AND z.hasta = '9999-12-31'::DATE)
            OR
            (p.ver_vigente = 'NO'    AND z.hasta <> '9999-12-31'::DATE
                                     AND z.desde <= p.fecha_hasta
                                     AND z.hasta >= p.fecha_desde)
            OR
            (p.ver_vigente = 'TODOS' AND (
                z.hasta = '9999-12-31'::DATE
                OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
            ))
        )
),
ranking AS (
    SELECT
        prestacion,
        COUNT(*)                                             AS volumen,
        SUM(valor)                                           AS valor_total,
        SUM(SUM(valor)) OVER ()                              AS gran_total,
        ROUND(
            SUM(valor) / NULLIF(SUM(SUM(valor)) OVER (), 0) * 100
        , 2)                                                 AS pct_ponderado,
        ROUND(
            SUM(SUM(valor)) OVER (
                ORDER BY SUM(valor) DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / NULLIF(SUM(SUM(valor)) OVER (), 0) * 100
        , 2)                                                 AS pct_acumulado,
        ROW_NUMBER() OVER (ORDER BY SUM(valor) DESC)         AS ranking
    FROM universo_filtrado
    GROUP BY prestacion
)
SELECT
    ranking,
    prestacion,
    volumen,
    valor_total,
    gran_total,
    pct_ponderado                       AS "% del total",
    pct_acumulado                       AS "% acumulado",
    CASE
        WHEN pct_acumulado <= 80 THEN 'A - ALTO IMPACTO'
        WHEN pct_acumulado <= 95 THEN 'B - IMPACTO MEDIO'
        ELSE                          'C - BAJO IMPACTO'
    END                                 AS clasificacion_abc
FROM ranking
ORDER BY valor_total DESC;



----- manu completo-----------------

WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2018-01-01'::DATE AS fecha_desde,
        '2026-03-25'::DATE AS fecha_hasta
),
universo_filtrado AS (
    SELECT z.prestacion,
           z.valor
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE
        z.lista_precios = 'LCOL30'
        AND (
            (p.ver_vigente = 'SI'    AND z.hasta = '9999-12-31'::DATE)
            OR
            (p.ver_vigente = 'NO'    AND z.hasta <> '9999-12-31'::DATE
                                     AND z.desde <= p.fecha_hasta
                                     AND z.hasta >= p.fecha_desde)
            OR
            (p.ver_vigente = 'TODOS' AND (
                z.hasta = '9999-12-31'::DATE
                OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
            ))
        )
),
ranking AS (
    SELECT
        prestacion,
        -- Nuevo: El valor de cada prestación (tomamos el máximo por si hay micro-variaciones)
        MAX(valor)                                           AS valor_unitario,
        COUNT(*)                                             AS frecuencia_registros,
        SUM(valor)                                           AS valor_total_acumulado,
        SUM(SUM(valor)) OVER ()                              AS gran_total_tabla,
        ROUND(
            SUM(valor) / NULLIF(SUM(SUM(valor)) OVER (), 0) * 100
        , 2)                                                 AS pct_ponderado,
        ROUND(
            SUM(SUM(valor)) OVER (
                ORDER BY SUM(valor) DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / NULLIF(SUM(SUM(valor)) OVER (), 0) * 100
        , 2)                                                 AS pct_acumulado,
        ROW_NUMBER() OVER (ORDER BY SUM(valor) DESC)         AS ranking_posicion
    FROM universo_filtrado
    GROUP BY prestacion
)
SELECT
    ranking_posicion                    AS "Ranking",
    prestacion                          AS "Código Prestación",
    valor_unitario                      AS "Valor Unitario ($)",
    frecuencia_registros                AS "Cantidad de Registros",
    valor_total_acumulado               AS "Monto Total Acumulado",
    pct_ponderado                       AS "% del Total",
    pct_acumulado                       AS "% Acumulado (Pareto)",
    CASE
        WHEN pct_acumulado <= 80 THEN 'A - ALTO IMPACTO'
        WHEN pct_acumulado <= 95 THEN 'B - IMPACTO MEDIO'
        ELSE                          'C - BAJO IMPACTO'
    END                                 AS clasificacion_abc
FROM ranking
ORDER BY valor_total_acumulado DESC; -- Ordenado de mayor a menor impacto


------------

------Cruzaado con la com.facturacion----
WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2025-01-01'::DATE AS fecha_desde, -- Ajustado a 2025 como pediste
        '2026-04-07'::DATE AS fecha_hasta
),
maestro_precios AS (
    -- Tu primera consulta: Base de precios configurados
    SELECT 
        z.prestacion,
        z.lista_precios,
        z.valor AS valor_maestro,
        z.centro_atencion AS centro_maestro,
        z.desde,
        z.hasta
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE z.lista_precios = 'LCOL30'
      AND (
          (p.ver_vigente = 'SI'    AND z.hasta = '9999-12-31'::DATE)
          OR
          (p.ver_vigente = 'NO'    AND z.hasta <> '9999-12-31'::DATE 
                                   AND z.desde <= p.fecha_hasta 
                                   AND z.hasta >= p.fecha_desde)
          OR
          (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
      )
),
actividad_facturacion AS (
    -- Tu segunda consulta: Lo que realmente se movió
    SELECT
        prestacion,
        desc_prestacion,
        EXTRACT(YEAR FROM fecha_inicio_prestacion) AS año,
        SUM(CANTIDAD_FACTURADA) AS total_cantidad,
        SUM(VALOR_NETO)         AS total_neto,
        SUM(TOTAL)              AS total_bruto
    FROM reds_comercial.com_facturacion
    WHERE fecha_inicio_prestacion >= '2025-01-01'::DATE
      AND fecha_inicio_prestacion <  '2026-04-07'::DATE
      AND anulado IS DISTINCT FROM 'X' -- Filtro común para no traer anulados
    GROUP BY 1, 2, 3
)
SELECT
    m.prestacion,
    f.desc_prestacion,
    m.valor_maestro          AS "Precio en Lista",
    m.lista_precios          AS "Lista",
    COALESCE(f.año, 2025)    AS "Año Actividad",
    COALESCE(f.total_cantidad, 0) AS "Cant. Facturada",
    COALESCE(f.total_neto, 0)     AS "Monto Neto Real",
    -- Cálculo de Pareto sobre lo real
    SUM(COALESCE(f.total_neto, 0)) OVER() AS gran_total_real,
    ROUND(
        (COALESCE(f.total_neto, 0) / NULLIF(SUM(COALESCE(f.total_neto, 0)) OVER(), 0)) * 100, 2
    ) AS pct_impacto
FROM maestro_precios m
LEFT JOIN actividad_facturacion f ON m.prestacion = f.prestacion
ORDER BY f.total_neto DESC NULLS LAST;



WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2025-01-01'::DATE AS fecha_desde,
        '2026-04-07'::DATE AS fecha_hasta
),
maestro_precios AS (
    -- Base de precios (Catálogo)
    SELECT 
        z.prestacion,
        z.lista_precios,
        z.valor AS valor_unitario,
        -- Suma total de todos los precios unitarios de la lista para el cálculo de proporción
        SUM(z.valor) OVER() AS suma_total_precios_lista
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE z.lista_precios = 'LCOL30'
      AND (
          (p.ver_vigente = 'SI'    AND z.hasta = '9999-12-31'::DATE)
          OR
          (p.ver_vigente = 'NO'    AND z.hasta <> '9999-12-31'::DATE 
                                   AND z.desde <= p.fecha_hasta 
                                   AND z.hasta >= p.fecha_desde)
          OR
          (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
      )
),
actividad_facturacion AS (
    -- Resumen de movimiento real desde 2025
    SELECT
        prestacion,
        desc_prestacion,
        SUM(CANTIDAD_FACTURADA) AS cantidad_total_facturada
    FROM reds_comercial.com_facturacion
    WHERE fecha_inicio_prestacion >= '2025-01-01'::DATE
      AND fecha_inicio_prestacion <  '2026-04-07'::DATE
      AND (anulado IS NULL OR anulado <> 'X')
    GROUP BY 1, 2
)
SELECT
    m.prestacion                        AS "Código",
    f.desc_prestacion                   AS "Descripción",
    m.valor_unitario                    AS "Valor Unitario ($)",
    -- % de este precio unitario respecto a la suma de todos los precios unitarios de la lista
    ROUND(
        (m.valor_unitario / NULLIF(m.suma_total_precios_lista, 0)) * 100, 4
    )                                   AS "% Proporción Precio",
    COALESCE(f.cantidad_total_facturada, 0) AS "Nivel de Actividad (Cant)",
    -- Clasificación rápida basada en el valor unitario
    CASE 
        WHEN m.valor_unitario >= (AVG(m.valor_unitario) OVER() * 2) THEN 'ALTO VALOR'
        ELSE 'ESTÁNDAR'
    END                                 AS "Perfil Precio"
FROM maestro_precios m
LEFT JOIN actividad_facturacion f ON m.prestacion = f.prestacion
ORDER BY m.valor_unitario DESC; -- Ordenado de mayor a menor precio unitario



WITH parametros AS (
    SELECT
        'SI'::TEXT         AS ver_vigente,
        '2025-01-01'::DATE AS fecha_desde,
        '2026-04-07'::DATE AS fecha_hasta
),
maestro_precios_agrupado AS (
    -- Agrupamos el maestro para que cada prestación sea única
    SELECT 
        z.prestacion,
        MAX(z.valor) AS valor_unitario -- Tomamos el valor máximo o actual
    FROM reds_comercial.zvld z
    CROSS JOIN parametros p
    WHERE z.lista_precios = 'LCOL30'
      AND (
          (p.ver_vigente = 'SI'    AND z.hasta = '9999-12-31'::DATE)
          OR
          (p.ver_vigente = 'NO'    AND z.hasta <> '9999-12-31'::DATE 
                                   AND z.desde <= p.fecha_hasta 
                                   AND z.hasta >= p.fecha_desde)
          OR
          (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
      )
    GROUP BY z.prestacion
),
maestro_con_totales AS (
    -- Calculamos el total sobre el maestro ya agrupado para evitar inflar el %
    SELECT 
        *,
        SUM(valor_unitario) OVER() AS suma_total_precios_lista
    FROM maestro_precios_agrupado
),
actividad_facturacion AS (
    -- Resumen de movimiento real (ya está agrupado por prestación)
    SELECT
        prestacion,
        MAX(desc_prestacion) AS glosa_prestacion, -- Traemos la glosa de aquí
        SUM(CANTIDAD_FACTURADA) AS cantidad_total_facturada
    FROM reds_comercial.com_facturacion
    WHERE fecha_inicio_prestacion >= '2025-01-01'::DATE
      AND fecha_inicio_prestacion <  '2026-04-07'::DATE
      AND (anulado IS NULL OR anulado <> 'X')
      -- Filtro anti-fármacos por descripción (opcional pero recomendado)
      AND desc_prestacion NOT ILIKE '%MEDICAMENTO%'
      AND desc_prestacion NOT ILIKE '%AMPOLLA%'
    GROUP BY 1
)
SELECT
    m.prestacion                        AS "Código",
    COALESCE(f.glosa_prestacion, 'SIN DESCRIPCIÓN') AS "Descripción",
    m.valor_unitario                    AS "Valor Unitario ($)",
    ROUND(
        (m.valor_unitario / NULLIF(m.suma_total_precios_lista, 0)) * 100, 4
    )                                   AS "% Proporción Precio",
    COALESCE(f.cantidad_total_facturada, 0) AS "Nivel de Actividad (Cant)",
    CASE 
        WHEN m.valor_unitario >= (AVG(m.valor_unitario) OVER() * 2) THEN 'ALTO VALOR'
        ELSE 'ESTÁNDAR'
    END                                 AS "Perfil Precio"
FROM maestro_con_totales m
LEFT JOIN actividad_facturacion f ON m.prestacion = f.prestacion
WHERE m.prestacion NOT LIKE '6%' -- Excluir fármacos por rango de código
  AND m.prestacion NOT LIKE '7%'
ORDER BY m.valor_unitario DESC;



-------------------

-----------.-----------------------------------------------------------------------------------------
--- CALCULA LAS PRESTACIONES PROMEDIO POR CADA TABLA, TRAE LAS---------------------------------------
-- UNITARIAS, LE CALCULA LA DESVIACION---------------------------------------------------------------
-------------- consulta base para VISUALIZAR --------------------------------------------------------
-----------------------------------------------------------------------------------------------------
SELECT
    z.desde                         AS periodo,
    EXTRACT(YEAR FROM z.desde)      AS año,
    z.condicion,
    z.tabla,
    z.centro_atencion,
    z.catalogo_prestacion,
    z.prestacion,
    z.clase_facturacion,
    z.tipo_paciente,
    z.lista_precios,
    z.valor                         AS valor_prestacion,
    -- NUEVA COLUMNA: Promedio de valor para ESTA prestación en toda la tabla filtrada
    --ROUND(AVG(z.valor) OVER(PARTITION BY z.prestacion), 2) AS promedio_valor_prestacion,
    -- NUEVA COLUMNA: Diferencia entre el valor actual y su promedio (para ver desviaciones)
    --ROUND(z.valor - AVG(z.valor) OVER(PARTITION BY z.prestacion), 2) AS desviacion_vs_promedio,
    z.unidad_descuento,
    z.cantidad_base,
    z.convenio_tradicional,
    COUNT(*) OVER ()                AS total_registros,
    CASE
        WHEN z.hasta >= '2026-04-22'::DATE THEN 'SI'
        ELSE 'NO'
    END                             AS vigente
FROM reds_comercial.zvld z
CROSS JOIN (
    SELECT
        'SI'::TEXT          AS ver_vigente,-- FILTRO PARA VER SI ESTAN VIGENTES O NO 
        '2010-01-01'::DATE  AS fecha_desde,
        '2026-04-22'::DATE  AS fecha_hasta
) AS p 
where 1=1 
  --and z.lista_precios = 'LCOL30'
  --and z.prestacion = '420'
  --and z.tabla = 'A899'
  AND (
    (p.ver_vigente = 'SI' AND z.hasta >= '2026-04-22'::DATE)
    OR
    (p.ver_vigente = 'NO' AND z.hasta <> '9999-12-31'::DATE AND z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)
    OR
    (p.ver_vigente = 'TODOS' AND (z.hasta = '9999-12-31'::DATE OR (z.desde <= p.fecha_hasta AND z.hasta >= p.fecha_desde)))
  )
ORDER BY z.prestacion, z.valor DESC;



SELECT DISTINCT 
    z.clase_episodio,
    z.centro_atencion  -- Eliminamos la coma que estaba después de esta columna
FROM 
    reds_comercial.zvld z 
WHERE 
    z.tabla = 'A948';



select*FROM reds_comercial.com_facturacion

select *from reds_comercial.com_facturacion;



