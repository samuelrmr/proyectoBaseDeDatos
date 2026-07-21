import java.sql.*;
import java.util.ArrayList;
import java.util.Scanner;

public class DemoJuego {

    public static void main(String[] args) {

        // IMPORTANTE: Por seguridad, no incluyas tus credenciales reales aquí al subir a GitHub.
        // Reemplaza con tus datos reales solo para pruebas locales.
        String USERNAME = "TU_USUARIO_AQUI";
        String PASSWORD = "TU_PASSWORD_AQUI";
        String CONN = "jdbc:oracle:thin:@orion.javeriana.edu.co:1521/LAB";

        Scanner sc = new Scanner(System.in);

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            Connection con = DriverManager.getConnection(CONN, USERNAME, PASSWORD);
            Statement stmt = con.createStatement();
            
            System.out.println("==================================================");
            System.out.println("  COLOMBIA: CRÓNICAS DEL CONFLICTO (Demo JDBC)  ");
            System.out.println("==================================================");
            System.out.println("Iniciando conexión a la base de datos...\n");

            // 1. Elegir Departamento
            ResultSet rsDept = stmt.executeQuery(
                    "SELECT DISTINCT departamento FROM Ubicacion ORDER BY departamento"
            );

            ArrayList<String> departamentos = new ArrayList<>();
            int index = 1;

            System.out.println("¿En qué departamento desea iniciar su investigación?");
            while (rsDept.next()) {
                String dept = rsDept.getString("departamento");
                departamentos.add(dept);
                System.out.println(index + ". " + dept);
                index++;
            }

            System.out.print("\nSeleccione un número: ");
            int opcionDept = sc.nextInt();
            sc.nextLine();

            if (opcionDept < 1 || opcionDept > departamentos.size()) {
                System.out.println("Opción inválida. Fin del demo.");
                return;
            }

            String departamentoSeleccionado = departamentos.get(opcionDept - 1);

            // 2. Elegir Municipio
            String queryMun = 
                    "SELECT DISTINCT u.municipio " +
                    "FROM Ubicacion u " +
                    "JOIN Evento e ON u.id_ubicacion = e.id_ubicacion " +
                    "WHERE u.departamento = ? " +
                    "ORDER BY u.municipio";

            PreparedStatement stmtMun = con.prepareStatement(queryMun);
            stmtMun.setString(1, departamentoSeleccionado);
            ResultSet rsMun = stmtMun.executeQuery();

            ArrayList<String> municipios = new ArrayList<>();
            index = 1;

            System.out.println("\n--- Región: " + departamentoSeleccionado + " ---");
            System.out.println("¿Qué municipio desea investigar?");
            while (rsMun.next()) {
                String mun = rsMun.getString("municipio");
                municipios.add(mun);
                System.out.println(index + ". " + mun);
                index++;
            }

            if (municipios.isEmpty()) {
                System.out.println("No hay municipios con eventos registrados en este departamento.");
                return;
            }

            System.out.print("\nSeleccione un número: ");
            int opcionMun = sc.nextInt();

            if (opcionMun < 1 || opcionMun > municipios.size()) {
                System.out.println("Opción inválida. Fin del demo.");
                return;
            }

            String municipioSeleccionado = municipios.get(opcionMun - 1);

            System.out.println("\n==================================================");
            System.out.println("  VIAJANDO A: " + municipioSeleccionado.toUpperCase() + ", " + departamentoSeleccionado.toUpperCase());
            System.out.println("==================================================\n");

            // 3. Mostrar Resumen del Municipio (Inteligencia)
            String queryResumen = 
                "SELECT COUNT(e.id_evento) AS total_eventos, " +
                "SUM(CASE WHEN te.tipo_evento IN ('Masacre', 'Asesinato selectivo') THEN 1 ELSE 0 END) AS eventos_mortales " +
                "FROM Evento e " +
                "JOIN Ubicacion u ON e.id_ubicacion = u.id_ubicacion " +
                "JOIN Tipo_evento te ON e.id_tipo_evento = te.ID_TIPO_EVENTO " +
                "WHERE u.municipio = ? AND u.departamento = ?";

            PreparedStatement stmtResumen = con.prepareStatement(queryResumen);
            stmtResumen.setString(1, municipioSeleccionado);
            stmtResumen.setString(2, departamentoSeleccionado);
            ResultSet rsResumen = stmtResumen.executeQuery();

            if (rsResumen.next()) {
                int totalEventos = rsResumen.getInt("total_eventos");
                int mortales = rsResumen.getInt("eventos_mortales");
                System.out.println("REPORTE DE INTELIGENCIA DE LA ZONA:");
                System.out.println("- Eventos históricos registrados: " + totalEventos);
                System.out.println("- Eventos letales (Masacres/Asesinatos selectivos): " + mortales);
                if (totalEventos > 0) {
                    System.out.println("- Tasa de letalidad histórica: " + ((mortales * 100) / totalEventos) + "%");
                }
            }

            // 4. Investigar Eventos Específicos
            System.out.println("\n¿Desea revisar los expedientes de los últimos eventos en esta zona? (1 = Sí, 2 = No)");
            int verEventos = sc.nextInt();
            
            if (verEventos == 1) {
                String queryEventos = 
                    "SELECT e.id_evento, e.fecha_inicio, te.tipo_evento " +
                    "FROM Evento e " +
                    "JOIN Ubicacion u ON e.id_ubicacion = u.id_ubicacion " +
                    "JOIN Tipo_evento te ON e.id_tipo_evento = te.ID_TIPO_EVENTO " +
                    "WHERE u.municipio = ? AND u.departamento = ? " +
                    "ORDER BY e.fecha_inicio DESC FETCH FIRST 5 ROWS ONLY";
                
                PreparedStatement stmtEventos = con.prepareStatement(queryEventos);
                stmtEventos.setString(1, municipioSeleccionado);
                stmtEventos.setString(2, departamentoSeleccionado);
                ResultSet rsEventos = stmtEventos.executeQuery();

                System.out.println("\n--- ÚLTIMOS EXPEDIENTES DISPONIBLES ---");
                boolean hayEventos = false;
                ArrayList<String> expedientes = new ArrayList<>();
                index = 1;

                while (rsEventos.next()) {
                    hayEventos = true;
                    String idEv = rsEventos.getString("id_evento");
                    Date fecha = rsEventos.getDate("fecha_inicio");
                    String tipo = rsEventos.getString("tipo_evento");
                    expedientes.add(idEv);
                    System.out.println(index + ". [ID: " + idEv + "] " + fecha + " - " + tipo);
                    index++;
                }

                if (hayEventos) {
                    System.out.print("\nSeleccione el número de expediente a investigar a fondo (0 para salir): ");
                    int opcExp = sc.nextInt();

                    if (opcExp > 0 && opcExp <= expedientes.size()) {
                        String idInvestigado = expedientes.get(opcExp - 1);
                        
                        System.out.println("\n>>> ABRIENDO EXPEDIENTE " + idInvestigado + " <<<");
                        
                        // Buscar Organizaciones Armadas involucradas
                        String queryOrg = "SELECT o.nombre_grupo FROM OrgArmada o " +
                                          "JOIN OrgArmada_participa_evento oe ON o.id_org = oe.id_org " +
                                          "WHERE oe.id_evento = ?";
                        PreparedStatement stmtOrg = con.prepareStatement(queryOrg);
                        stmtOrg.setString(1, idInvestigado);
                        ResultSet rsOrg = stmtOrg.executeQuery();
                        
                        System.out.print("- Grupos Armados Involucrados: ");
                        boolean tieneGrupos = false;
                        while(rsOrg.next()) {
                            System.out.print(rsOrg.getString("nombre_grupo") + " | ");
                            tieneGrupos = true;
                        }
                        if(!tieneGrupos) System.out.print("Ninguno registrado/Desconocido");
                        System.out.println();

                        // Buscar Comunidades afectadas
                        String queryCom = "SELECT c.nombre_comunidad, c.tipo_comunidad FROM Comunidad c " +
                                          "JOIN Evento e ON c.id_comunidad = e.id_comunidad " +
                                          "WHERE e.id_evento = ?";
                        PreparedStatement stmtCom = con.prepareStatement(queryCom);
                        stmtCom.setString(1, idInvestigado);
                        ResultSet rsCom = stmtCom.executeQuery();
                        if(rsCom.next()) {
                            String nomCom = rsCom.getString("nombre_comunidad");
                            String tipCom = rsCom.getString("tipo_comunidad");
                            System.out.println("- Comunidad Afectada: " + (nomCom != null ? nomCom : "Sin nombre") + " (" + tipCom + ")");
                        } else {
                            System.out.println("- Comunidad Afectada: No hay datos directos de comunidad");
                        }
                    }
                }
            }

            System.out.println("\n--- Fin de la demostración. ¡Gracias por jugar! ---");

            con.close();

        } catch (Exception e) {
            System.out.println("Error crítico en el sistema: " + e.getMessage());
        } finally {
            sc.close();
        }
    }
}
