CREATE TABLE Ubicacion (
    id_ubicacion    VARCHAR2(5)   NOT NULL,
    municipio       VARCHAR2(30)  NOT NULL,
    departamento    VARCHAR2(30)  NOT NULL,
    tipo_territorio VARCHAR2(20),
    CONSTRAINT Ubicacion_PK PRIMARY KEY (id_ubicacion),
    CONSTRAINT territorio CHECK (tipo_territorio IN ('Rural', 'Urbano', 'Selva', 'Rio', 'Montaña', 'Otro'))
);



CREATE TABLE Tipo_evento (
	ID_TIPO_EVENTO   VARCHAR2(5) NOT NULL,
	Tipo_evento      VARCHAR2(50),
	CONSTRAINT Tipo_evento_PK PRIMARY KEY (ID_TIPO_EVENTO),
	CONSTRAINT Tipo_evento_UN UNIQUE (Tipo_evento)
);





CREATE TABLE OrgArmada (
    id_org       VARCHAR2(5)  NOT NULL,
    tipo_grupo   VARCHAR2(20) NOT NULL,
    nombre_grupo VARCHAR2(20) NOT NULL,
    CONSTRAINT OrgArmada_PK PRIMARY KEY (id_org),
    CONSTRAINT chk_tipo_grupo CHECK (
        tipo_grupo IN ('Guerrilla', 'Paramilitar', 'Bacrim')
    )
);


CREATE TABLE Comunidad (
    id_comunidad     VARCHAR2(5)  NOT NULL,
    tipo_comunidad   VARCHAR2(20) NOT NULL,
    nombre_comunidad VARCHAR2(20),
    CONSTRAINT Comunidad_PK PRIMARY KEY (id_comunidad),
    CONSTRAINT chk_tipo_comunidad CHECK (
        tipo_comunidad IN ('Campesina', 'Indigena', 'Afrodescendiente', 'Otra')
    )
);


CREATE TABLE Persona (
    id_persona     VARCHAR2(5)  NOT NULL,
    nombre_persona VARCHAR2(20),
    genero         VARCHAR2(20),
    edad           NUMBER(2),
    rol_persona    VARCHAR2(50) NOT NULL,
    CONSTRAINT Persona_PK PRIMARY KEY (id_persona),
    CONSTRAINT chk_genero CHECK (genero IN ('M', 'F', 'O')),
    CONSTRAINT chk_edad CHECK (edad BETWEEN 1 AND 99),
    CONSTRAINT chk_roles CHECK (rol_persona IN ('Víctima', 'Testigo', 'Pariente', 'Victimario', 'Otro'))
);


CREATE TABLE InstitucionEstado (
    id_institucion     VARCHAR2(5)  NOT NULL,
    nombre_institucion VARCHAR2(50) NOT NULL,
    tipo_institucion   VARCHAR2(30),
    nivel              VARCHAR2(20),
    CONSTRAINT InstitucionEstado_PK PRIMARY KEY (id_institucion),
    CONSTRAINT chk_tipo_institucion CHECK (
        tipo_institucion IN ('Militar', 'Judicial', 'Administrativa', 'Policial', 'Otra')
    ),
    CONSTRAINT chk_nivel CHECK (
        nivel IN ('Nacional', 'Departamental', 'Municipal')
    )
);


CREATE TABLE Externos (
    id_externo VARCHAR2(5)  NOT NULL,
    nombre     VARCHAR2(30) NOT NULL,
    alcance    VARCHAR2(20) NOT NULL,
    CONSTRAINT Externos_PK PRIMARY KEY (id_externo),
    CONSTRAINT chk_alcance CHECK (alcance IN ('Nacional', 'Internacional'))
);

CREATE TABLE Evento (
    id_evento      VARCHAR2(5)  NOT NULL,
    fecha_inicio   DATE NOT NULL,
    fecha_fin      DATE,
    id_ubicacion   VARCHAR2(5) NOT NULL,
    id_tipo_evento VARCHAR2(5) NOT NULL,
    id_comunidad   VARCHAR2(5),
    CONSTRAINT Evento_PK PRIMARY KEY (id_evento),
    CONSTRAINT Ubicacion_FK FOREIGN KEY (id_ubicacion) REFERENCES Ubicacion(id_ubicacion),
    CONSTRAINT Evento_Comunidad_FK FOREIGN KEY (id_comunidad) REFERENCES Comunidad(id_comunidad),
    CONSTRAINT Evento_Tipo_evento_FK FOREIGN KEY (id_tipo_evento) REFERENCES Tipo_evento(ID_TIPO_EVENTO),
    CONSTRAINT chk_fechas CHECK (
        fecha_inicio >= DATE '1980-01-01'
        AND (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
    )
);

CREATE TABLE Consecuencia (
    id_consecuencia   VARCHAR2(5)  NOT NULL,
    tipo_consecuencia VARCHAR2(30) NOT NULL,
    fecha             DATE,
    id_evento         VARCHAR2(5),
    CONSTRAINT Consecuencia_PK PRIMARY KEY (id_consecuencia),
    CONSTRAINT Evento_FKv5 FOREIGN KEY (id_evento) REFERENCES Evento(id_evento),
    CONSTRAINT chk_fecha_cons CHECK (fecha IS NULL OR fecha >= DATE '1980-01-01')
);


CREATE TABLE Institucion_participa_evento (
    ID_INS         VARCHAR2(5) NOT NULL,
    id_institucion VARCHAR2(5),
    id_evento      VARCHAR2(5) NOT NULL,
    CONSTRAINT institucion_evento_PK PRIMARY KEY (ID_INS),
    CONSTRAINT institucionEstado_FK FOREIGN KEY (id_institucion) REFERENCES InstitucionEstado(id_institucion),
    CONSTRAINT Evento_FK FOREIGN KEY (id_evento) REFERENCES Evento(id_evento)
);


CREATE TABLE OrgArmada_participa_evento (
    id_org    VARCHAR2(5) NOT NULL,
    id_evento VARCHAR2(5) NOT NULL,
    CONSTRAINT orgArmada_evento_PK PRIMARY KEY (id_org, id_evento),
    CONSTRAINT OrgArmada_FK FOREIGN KEY (id_org) REFERENCES OrgArmada(id_org),
    CONSTRAINT Evento_FKv1 FOREIGN KEY (id_evento) REFERENCES Evento(id_evento)
);


CREATE TABLE Persona_participa_evento (
    ID_PER     VARCHAR2(5) NOT NULL,
    id_persona VARCHAR2(5),
    id_evento  VARCHAR2(5) NOT NULL,
    CONSTRAINT persona_evento_PK PRIMARY KEY (ID_PER),
    CONSTRAINT Persona_FK FOREIGN KEY (id_persona) REFERENCES Persona(id_persona),
    CONSTRAINT Evento_FKv3 FOREIGN KEY (id_evento) REFERENCES Evento(id_evento)
);


CREATE TABLE Externo_participa_evento (
    ID_EX      VARCHAR2(5) NOT NULL,
    id_externo VARCHAR2(5),
    id_evento  VARCHAR2(5) NOT NULL,
    CONSTRAINT externo_evento_PK PRIMARY KEY (ID_EX),
    CONSTRAINT Externos_FK FOREIGN KEY (id_externo) REFERENCES Externos(id_externo),
    CONSTRAINT Evento_FKv4 FOREIGN KEY (id_evento) REFERENCES Evento(id_evento)
);

CREATE INDEX EVENTO_PERSONA_IDX ON Persona_participa_evento (id_evento, id_persona);
CREATE INDEX EVENTO_COMUNIDAD_IDX ON Comunidad_participa_evento (id_evento, id_comunidad);
CREATE INDEX UBICACION_IDX ON Evento (id_ubicacion);
CREATE INDEX EVENTO_CONSECUENCIA_IDX ON Consecuencia (id_evento);

CREATE INDEX FECHAS_IDX on Evento (fecha_inicio, fecha_fin);
CREATE INDEX MUN_IDX on Ubicacion (municipio);
CREATE INDEX TIPO_EVENTO_IDX on Evento (id_tipo_evento);

