package com.bank.db;

import java.sql.*;
import javax.swing.table.DefaultTableModel;
import javax.swing.JOptionPane;
import java.math.BigDecimal;
import java.util.List;
import java.util.ArrayList;
import com.bank.model.Transaction;  

/**
 * ትራንዛክሽን መረጃዎችን ከዳታቤዝ ለማምጣት እና አዲስ ለመመዝገብ የሚያገለግል ክፍል
 */
public class TransactionDAO {

    private final String[] adminColumnNames = {
        "ID", "Sender Acc", "Receiver Acc", "Type", "Amount", "Description", "Date"
    };

    /**
     * አዲስ ትራንዛክሽን ለመመዝገብ (ለTransfer, Airtime, etc.)
     */
    public boolean recordTransaction(String senderAcc, String receiverAcc, String type, 
                                   double amount, String desc) {
        
        String sql = "INSERT INTO Transactions " +
                     "(SenderAccount, ReceiverAccount, TransactionType, Amount, Description, TransactionDate) " +
                     "VALUES (?, ?, ?, ?, ?, GETDATE())";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, senderAcc);
            pstmt.setString(2, receiverAcc);
            pstmt.setString(3, type);
            pstmt.setDouble(4, amount);
            pstmt.setString(5, desc);
            
            return pstmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            handleError("ትራንዛክሽን መመዝገብ አልተቻለም", e);
            return false;
        }
    }

    /**
     * ሁሉንም ትራንዛክሽን ለአድሚን ፓናል (Swing JTable) ያዘጋጃል
     */
    public DefaultTableModel getAllTransactionHistory() {
        DefaultTableModel model = new DefaultTableModel(adminColumnNames, 0) {
            @Override
            public boolean isCellEditable(int row, int column) {
                return false; 
            }
        };
        
        String sql = "SELECT * FROM Transactions ORDER BY TransactionDate DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                model.addRow(extractRowData(rs));
            }
        } catch (SQLException e) {
            handleError("የዳታቤዝ ስህተት (All History)", e);
        }
        return model;
    }

    /**
     * በአካውንት ቁጥር ፈልጎ ለማምጣት (ለ Swing Search)
     */
    public DefaultTableModel searchTransactions(String accNum) {
        DefaultTableModel model = new DefaultTableModel(adminColumnNames, 0);
        String sql = "SELECT * FROM Transactions WHERE SenderAccount LIKE ? OR ReceiverAccount LIKE ? " +
                     "ORDER BY TransactionDate DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            String searchPattern = "%" + accNum + "%";
            pstmt.setString(1, searchPattern);
            pstmt.setString(2, searchPattern);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    model.addRow(extractRowData(rs));
                }
            }
        } catch (SQLException e) {
            handleError("የፍለጋ ስህተት", e);
        }
        return model;
    }

    /**
     * ለዌብ ዳሽቦርድ (JSP) የቅርብ ጊዜ 5 ግብይቶችን ለማምጣት
     */
    public List<Transaction> getRecentWebHistory(String accNum) {
        List<Transaction> list = new ArrayList<>();
        // JOIN በመጠቀም የተቀባዩን ስም ጭምር ያመጣል
        String sql = "SELECT TOP 5 T.*, A.AccountHolder as ReceiverName " +
                     "FROM Transactions T " +
                     "LEFT JOIN Accounts A ON T.ReceiverAccount = A.AccountNumber " +
                     "WHERE T.SenderAccount = ? OR T.ReceiverAccount = ? " +
                     "ORDER BY T.TransactionDate DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, accNum);
            pstmt.setString(2, accNum);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Transaction t = new Transaction();
                    t.setAmount(rs.getDouble("Amount"));
                    t.setSenderAccount(rs.getString("SenderAccount"));
                    t.setReceiverAccount(rs.getString("ReceiverAccount"));
                    t.setReceiverName(rs.getString("ReceiverName"));
                    t.setTransactionType(rs.getString("TransactionType"));
                    t.setTransactionDate(rs.getTimestamp("TransactionDate"));
                    list.add(t);
                }
            }
        } catch (SQLException e) {
            System.err.println("Web History Error: " + e.getMessage());
        }
        return list;
    }

    private Object[] extractRowData(ResultSet rs) throws SQLException {
        return new Object[]{
            rs.getInt("ID"),
            rs.getString("SenderAccount"),
            rs.getString("ReceiverAccount"),
            rs.getString("TransactionType"),
            rs.getBigDecimal("Amount"),
            rs.getString("Description"),
            rs.getTimestamp("TransactionDate")
        };
    }

    private void handleError(String message, Exception e) {
        System.err.println(message + ": " + e.getMessage());
        // ሰርቨር ላይ JOptionPane ችግር ስለሚፈጥር ቼክ ይደረጋል
        if (java.awt.GraphicsEnvironment.isHeadless()) {
             return;
        }
        JOptionPane.showMessageDialog(null, message, "Database Error", JOptionPane.ERROR_MESSAGE);
    }
}