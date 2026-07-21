CREATE OR REPLACE PROCEDURE InformeEventosUbicacion(
    p_fecha_inicio IN DATE,
    p_fecha_fin IN DATE,
    p_cursor OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN p_cursor FOR
        SELECT 
            u.departamento,
            COUNT(e.id_evento) AS total_eventos
        FROM Ubicacion u
        INNER JOIN Evento e 
            ON u.id_ubicacion = e.id_ubicacion
        WHERE e.fecha_inicio BETWEEN p_fecha_inicio AND p_fecha_fin
        GROUP BY u.departamento
        ORDER BY total_eventos DESC;
END;
/

CREATE OR REPLACE PROCEDURE AnalisisParticipacionOrg(
    p_fecha_inicio IN DATE,
    p_fecha_fin IN DATE,
    p_cursor OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN p_cursor FOR
        SELECT 
            oa.nombre_grupo,
            oa.tipo_grupo,

            COUNT(CASE 
                    WHEN e.fecha_inicio BETWEEN p_fecha_inicio AND p_fecha_fin 
                    THEN ope.id_evento 
                 END) AS eventos_participados,

            COUNT(DISTINCT CASE 
                              WHEN e.fecha_inicio BETWEEN p_fecha_inicio AND p_fecha_fin 
                              THEN e.id_ubicacion 
                           END) AS ubicaciones_distintas

        FROM OrgArmada oa
        LEFT JOIN OrgArmada_participa_evento ope 
            ON oa.id_org = ope.id_org
        LEFT JOIN Evento e 
            ON ope.id_evento = e.id_evento
        GROUP BY 
            oa.nombre_grupo,
            oa.tipo_grupo
        ORDER BY eventos_participados DESC;
END;
/

CREATE OR REPLACE PROCEDURE ReporteVictimizacion(
    p_genero IN VARCHAR2 DEFAULT NULL,
    p_edad_min IN NUMBER DEFAULT 0,
    p_edad_max IN NUMBER DEFAULT 99,
    p_cursor OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN p_cursor FOR
        SELECT 
            p.genero,
            p.edad,
            p.rol_persona,
            COUNT(ppe.id_evento) AS eventos_involucrado,
            u.departamento,
            u.municipio
        FROM Persona p
        INNER JOIN Persona_participa_evento ppe 
            ON p.id_persona = ppe.id_persona
        INNER JOIN Evento e 
            ON ppe.id_evento = e.id_evento
        INNER JOIN Ubicacion u 
            ON e.id_ubicacion = u.id_ubicacion
        WHERE (p.genero = p_genero OR p_genero IS NULL)
          AND p.edad BETWEEN p_edad_min AND p_edad_max
          AND p.rol_persona IN ('Víctima', 'Testigo')
        GROUP BY 
            p.genero,
            p.edad,
            p.rol_persona,
            u.departamento,
            u.municipio
        ORDER BY 
            eventos_involucrado DESC;
END;
/

CREATE OR REPLACE PROCEDURE PresenciaGruposDepartamento(
    p_departamento IN VARCHAR2,
    p_cursor OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN p_cursor FOR
        SELECT 
            oa.nombre_grupo,
            oa.tipo_grupo,
            COUNT(ope.id_evento) as total_eventos,
            MIN(e.fecha_inicio) as primera_aparicion,
            MAX(e.fecha_inicio) as ultima_aparicion
        FROM OrgArmada oa
        INNER JOIN OrgArmada_participa_evento ope ON oa.id_org = ope.id_org
        INNER JOIN Evento e ON ope.id_evento = e.id_evento
        INNER JOIN Ubicacion u ON e.id_ubicacion = u.id_ubicacion
        WHERE u.departamento = p_departamento
        GROUP BY oa.nombre_grupo, oa.tipo_grupo
        ORDER BY total_eventos DESC;
END;
/

CREATE OR REPLACE FUNCTION TotalVictimasPorDepartamento(
    p_departamento IN VARCHAR2
)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(p.id_persona)
    INTO v_total
    FROM Persona p
    INNER JOIN Persona_participa_evento ppe 
        ON p.id_persona = ppe.id_persona
    INNER JOIN Evento e
        ON ppe.id_evento = e.id_evento
    INNER JOIN Ubicacion u
        ON e.id_ubicacion = u.id_ubicacion
    WHERE p.rol_persona = 'Víctima'
      AND u.departamento = p_departamento;

    RETURN v_total;
END;
/

CREATE OR REPLACE FUNCTION MunicipiosPorGrupo(
    p_nombre_grupo IN VARCHAR2
)
RETURN SYS_REFCURSOR
IS
    v_cursor SYS_REFCURSOR;
BEGIN
    OPEN v_cursor FOR
        SELECT DISTINCT 
            u.municipio,
            u.departamento
        FROM OrgArmada oa
        JOIN OrgArmada_participa_evento ope
            ON oa.id_org = ope.id_org
        JOIN Evento e
            ON ope.id_evento = e.id_evento
        JOIN Ubicacion u
            ON e.id_ubicacion = u.id_ubicacion
        WHERE LOWER(oa.nombre_grupo) = LOWER(p_nombre_grupo)
        ORDER BY u.departamento, u.municipio;

    RETURN v_cursor;
END;
/

CREATE OR REPLACE FUNCTION DiversidadComunidadDepto(
    p_departamento IN VARCHAR2
)
RETURN SYS_REFCURSOR
IS
    v_cursor SYS_REFCURSOR;
BEGIN
    OPEN v_cursor FOR
        SELECT 
            c.tipo_comunidad,
            COUNT(e.id_evento) AS total_eventos
        FROM Comunidad c
        JOIN Evento e
            ON c.id_comunidad = e.id_comunidad
        JOIN Ubicacion u
            ON e.id_ubicacion = u.id_ubicacion
        WHERE UPPER(u.departamento) = UPPER(p_departamento)
        GROUP BY c.tipo_comunidad
        ORDER BY total_eventos DESC;

    RETURN v_cursor;
END;
/