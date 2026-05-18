package com.bank.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
    
    // 1. Database Connection URL
    // If 'localhost' does not work, use your PC name (e.g., 'LAPTOP-XXXX')
    private static final String URL = "jdbc:sqlserver://localhost:1433;"
            + "databaseName=BankDB;"
            + "encrypt=true;"
            + "trustServerCertificate=true;";
            
    // 2. SQL Server Credentials (Ensure these match your SQL Server Management Studio setup)
    private static final String USER = "sa"; 
    private static final String PASS = "123456"; 

    /**
     * Establishes and returns a new connection to the database.
     */
    public static Connection getConnection() throws SQLException {
        try {
            // 3. Register the SQL Server JDBC Driver (Required for Servlets)
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            
            // 4. Create the connection
            Connection conn = DriverManager.getConnection(URL, USER, PASS);
            
            if (conn != null) {
                return conn;
            }
            
        } catch (ClassNotFoundException e) {
            System.err.println("Driver Error: JDBC Driver not found! " + e.getMessage());
            throw new SQLException("SQL Driver Not Found! Make sure to add the mssql-jdbc jar to your Libraries.");
        } catch (SQLException e) {
            System.err.println("Connection Error: Unable to connect to database. " + e.getMessage());
            // Ensure SQL Server is running and the TCP/IP protocol is enabled
            throw e;
        }
        return null;
    }

    /**
     * Main method to test the database connection independently.
     */
    public static void main(String[] args) {
        System.out.println("Testing database connection...");
        try (Connection c = getConnection()) {
            if (c != null && !c.isClosed()) {
                System.out.println("------------------------------------");
                System.out.println("✅ Connection successful!");
                System.out.println("Database: BankDB is now reachable.");
                System.out.println("------------------------------------");
            }
        } catch (SQLException e) {
            System.err.println("❌ Connection failed!");
            System.err.println("Reason: " + e.getMessage());
        }
    }
}