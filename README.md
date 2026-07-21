# Proyecto Base de Datos: Conflicto Armado en Colombia 🇨🇴

*[Read this in English below](#english-version)*

Este repositorio contiene el diseño, modelado e implementación de una base de datos relacional orientada a estructurar y analizar datos sobre el conflicto armado en Colombia, abarcando eventos desde 1980. El proyecto permite registrar información detallada sobre eventos históricos, organizaciones armadas, comunidades afectadas, personas involucradas (víctimas, testigos, victimarios) e instituciones del Estado.

## Autores 
- Mariana Grijalba
- Alejandro Villamil
- Laura Catalina Gomez
- Samuel Rodríguez

## Contexto Académico 
- **Materia:** Bases de Datos
- **Profesor:** Luis Gabriel Sandoval
- **Institución:** Pontificia Universidad Javeriana de Colombia

## Contenido del Repositorio 
- `DDL.sql`: Script de creación de tablas (Data Definition Language) con sus respectivas llaves primarias, foráneas y restricciones (CHECK constraints).
- `InserciónDatos.sql`: Script con los datos iniciales o de prueba para poblar la base de datos.
- `Consultas_entrega_final.sql`: Script con consultas SQL avanzadas para la extracción y análisis de información.
- `Procedmientos&Funciones_entrega_final.sql`: Funciones, procedimientos almacenados y lógica de negocio.
- `Diagrama_final.dmd`: Diagrama de la base de datos.
- `Documento Técnico (Grupo 1).pdf` / `PROY2Grupo1Nov20.pdf`: Documentación técnica, modelo entidad-relación y justificación del diseño.
- `DemoJuego.java`: Demo interactivo en consola para probar consultas a la base de datos simulando un juego de investigación.

## 🚀 Ejecución y Pruebas (Demo JDBC)

Para ejecutar el archivo `DemoJuego.java`, ten en cuenta los siguientes requisitos:

> [!IMPORTANT]
> **Requisitos de Conexión:** 
> - Este proyecto se conecta directamente al servidor Oracle de la universidad (`orion.javeriana.edu.co`). Por lo tanto, **es estrictamente necesario estar conectado a la red de la universidad o usar su VPN** para que funcione.
> - Debes colocar un usuario y contraseña válidos en el archivo `DemoJuego.java` (variables `USERNAME` y `PASSWORD`). **Por seguridad, no subas tus credenciales reales a GitHub.**
> - Se requiere el driver de Oracle (`ojdbc8.jar`) en el *classpath* para establecer la conexión.

**Comandos para ejecutar en terminal (Mac/Linux):**
```bash
# 1. Compilar el archivo Java
javac DemoJuego.java

# 2. Ejecutar incluyendo el driver de Oracle
java -cp ".:ojdbc8.jar" DemoJuego
```

---

<a name="english-version"></a>
# Database Project: Armed Conflict in Colombia

This repository contains the design, modeling, and implementation of a relational database aimed at structuring and analyzing data related to the armed conflict in Colombia, covering events from 1980 onwards. The project allows for detailed record-keeping of historical events, armed organizations, affected communities, involved individuals (victims, witnesses, perpetrators), and state institutions.

## Authors 
- Mariana Grijalba
- Alejandro Villamil
- Laura Catalina Gomez
- Samuel Rodríguez

## Academic Context
- **Course:** Databases (Bases de Datos)
- **Professor:** Luis Gabriel Sandoval
- **Institution:** Pontificia Universidad Javeriana, Colombia

## Repository Contents
- `DDL.sql`: Table creation script (Data Definition Language) including primary keys, foreign keys, and CHECK constraints.
- `InserciónDatos.sql`: Script containing the initial/mock data to populate the database.
- `Consultas_entrega_final.sql`: Script with advanced SQL queries for data extraction and analysis.
- `Procedmientos&Funciones_entrega_final.sql`: Functions, stored procedures, and business logic.
- `Diagrama_final.dmd`: Database diagram.
- `Documento Técnico (Grupo 1).pdf` / `PROY2Grupo1Nov20.pdf`: Technical documentation, entity-relationship model, and design justification.
- `DemoJuego.java`: Interactive console demo to test database queries simulating an investigation game.

## 🚀 Execution and Testing (JDBC Demo)

To run the `DemoJuego.java` file, please note the following requirements:

> [!IMPORTANT]
> **Connection Requirements:** 
> - This project connects directly to the university's Oracle server (`orion.javeriana.edu.co`). Therefore, **it is strictly necessary to be connected to the university's network or use their VPN** for it to work.
> - You must provide a valid username and password in the `DemoJuego.java` file (variables `USERNAME` and `PASSWORD`). **For security reasons, do not upload your real credentials to GitHub.**
> - The Oracle JDBC driver (`ojdbc8.jar`) is required in the classpath to establish the connection.

**Commands to run in terminal (Mac/Linux):**
```bash
# 1. Compile the Java file
javac DemoJuego.java

# 2. Run including the Oracle driver
java -cp ".:ojdbc8.jar" DemoJuego
```
