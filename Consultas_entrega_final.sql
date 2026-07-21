--1. ¿Qué regiones tienen la mayor tasa de abandono por parte del estado?--

SELECT 
    u.departamento AS region,
    COUNT(e.id_evento) AS total_eventos,
    SUM(
        CASE 
            WHEN ie.id_institucion IS NULL THEN 1 
            ELSE 0 
        END
    ) AS eventos_sin_estado,
    ROUND(
        SUM(CASE WHEN ie.id_institucion IS NULL THEN 1 ELSE 0 END) * 1.0 /
        COUNT(e.id_evento), 
    3
    ) AS tasa_abandono
FROM Evento e
JOIN Ubicacion u ON e.id_ubicacion = u.id_ubicacion
LEFT JOIN Institucion_participa_evento ie 
    ON e.id_evento = ie.id_evento
GROUP BY u.departamento
ORDER BY tasa_abandono DESC;


--2. ¿Por municipio, que proporción de los eventos acaban con víctimas mortales?--

SELECT
    u.municipio,
    COUNT(e.id_evento) AS total_eventos,
    SUM(
        CASE
            WHEN e.tipo_evento IN ('Masacre', 'Asesinato selectivo') THEN 1
            ELSE 0
        END
    ) AS eventos_mortales,
    ROUND(
        SUM(
            CASE
                WHEN e.tipo_evento IN ('Masacre', 'Asesinato selectivo') THEN 1
                ELSE 0
            END
        ) * 1.0 / COUNT(e.id_evento),
        3
    ) AS proporcion_mortalidad
FROM Evento e
JOIN Ubicacion u
    ON e.id_ubicacion = u.id_ubicacion
GROUP BY
    u.municipio
ORDER BY
    proporcion_mortalidad DESC;



--3. ¿Qué tipo de eventos suelen necesitar intervención por parte de organizaciones internacionales?--

SELECT 
    e.tipo_evento,
    COUNT(DISTINCT e.id_evento) AS eventos_con_intervencion_internacional
FROM Evento e
JOIN Externo_participa_evento exe ON e.id_evento = exe.id_evento
JOIN Externos ex ON exe.id_externo = ex.id_externo
WHERE ex.alcance = 'Internacional'
GROUP BY e.tipo_evento
ORDER BY eventos_con_intervencion_internacional DESC;

--4. ¿Qué tipo de comunidad es la más afectada por eventos violentos?--

SELECT
    c.tipo_comunidad,
    COUNT(DISTINCT e.id_evento) AS eventos_por_tipo
FROM Comunidad c
JOIN Evento e
    ON c.id_comunidad = e.id_comunidad
JOIN Tipo_evento te
    ON e.id_tipo_evento = te.id_tipo_evento
WHERE te.tipo_evento IN (
    'Minas antipersona', 'Enfrentamientos intergrupal',
    'Atentados', 'Masacre', 'Violencia sexual',
    'Tortura', 'Secuestro', 'Extorsión', 'Asesinato selectivo'
)
GROUP BY c.tipo_comunidad
ORDER BY eventos_por_tipo DESC;

--5. ¿Cuáles son los eventos con mayor número de actores involucrados por tipo de territorio y año?--


SELECT
    u.tipo_territorio,
    EXTRACT(YEAR FROM e.fecha_inicio) AS anio,
    e.id_evento,
    (
        COUNT(per.id_persona)
      + COUNT(ins.id_institucion)
      + COUNT(org.id_org)
      + COUNT(ext.id_externo)
      + SUM(CASE WHEN e.id_comunidad IS NOT NULL THEN 1 ELSE 0 END)
    ) AS total_actores
FROM Evento e
JOIN Ubicacion u ON e.id_ubicacion = u.id_ubicacion
LEFT JOIN Persona_participa_evento     per ON e.id_evento = per.id_evento
LEFT JOIN Institucion_participa_evento ins ON e.id_evento = ins.id_evento
LEFT JOIN OrgArmada_participa_evento   org ON e.id_evento = org.id_evento
LEFT JOIN Externo_participa_evento     ext ON e.id_evento = ext.id_evento
GROUP BY
    u.tipo_territorio,
    EXTRACT(YEAR FROM e.fecha_inicio),
    e.id_evento
ORDER BY total_actores DESC;

