package com.bank.db;

import static com.bank.db.DatabaseConnection.getConnection;
import java.util.List;
import java.util.ArrayList;
import com.bank.model.Account;
import java.sql.*;
import com.bank.model.Transaction;
import java.util.Vector;
public class AccountDAO {

    // 1. አካውንት መኖሩን ቼክ ለማድረግ
    public boolean isAccountExists(String accNum) {
        String sql = "SELECT 1 FROM Accounts WHERE AccountNumber = ?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {
            pst.setString(1, accNum);
            try (ResultSet rs = pst.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("Check Error: " + e.getMessage());
            return false;
        }
    }

    // 2. ለአዲስ ምዝገባ (Registration)
   // 2. ለአዲስ ምዝገባ (Registration) - ሰዓትንና ፓስዎርድን ጨምሮ
   public boolean saveAccount(Account acc, String password) {
    // በፎቶህ ላይ ባለው መሰረት ስሞቹ በትክክል ተጽፈዋል
    String sql = "INSERT INTO Accounts (AccountNumber, AccountHolder, PhoneNumber, Email, Address, Balance, Password, CreatedAt) "
               + "VALUES (?, ?, ?, ?, ?, ?, ?, GETDATE())";
    
    try (Connection con = DatabaseConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, acc.getAccountNumber());
        pst.setString(2, acc.getAccountHolder());
        pst.setString(3, acc.getPhoneNumber());
        pst.setString(4, acc.getEmail());
        pst.setString(5, acc.getAddress());
        pst.setDouble(6, acc.getBalance());
        pst.setString(7, password); 
        
        int rowsAffected = pst.executeUpdate();
        
        if (rowsAffected > 0) {
            System.out.println("Success: Account " + acc.getAccountNumber() + " registered.");
        }
        return rowsAffected > 0;
        
    } catch (SQLException e) {
        // እዚህ የሚመጣውን ስህተት NetBeans Output ላይ አንብበው
        System.err.println("CRITICAL ERROR in saveAccount: " + e.getMessage());
        e.printStackTrace(); 
        return false;
    }
} 
   public List<Transaction> getRecentTransactions(String accNum) {
        List<Transaction> list = new ArrayList<>();
        String sql = "SELECT TOP 5 t.*, a.AccountHolder as ReceiverName " +
                     "FROM Transactions t " +
                     "LEFT JOIN Accounts a ON t.ReceiverAccount = a.AccountNumber " +
                     "WHERE t.SenderAccount = ? OR t.ReceiverAccount = ? " +
                     "ORDER BY t.TransactionDate DESC";

        try (Connection con = getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {
            
            pst.setString(1, accNum);
            pst.setString(2, accNum);
            
            try (ResultSet rs = pst.executeQuery()) {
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
            e.printStackTrace();
        }
        return list;
    }
    // 3. ስልክ ቁጥር ቀድሞ መኖሩን ለማረጋገጥ
    public boolean isPhoneNumberExists(String phoneNumber) {
        String sql = "SELECT 1 FROM Accounts WHERE PhoneNumber = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, phoneNumber);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 4. ኢሜይል ቀድሞ መኖሩን ለማረጋገጥ
    public boolean isEmailExists(String email) {
        String sql = "SELECT 1 FROM Accounts WHERE Email = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 5. ፓስወርድ ቀድሞ መኖሩን ለማረጋገጥ
   public boolean isPasswordExists(String hashedHash) {
        String sql = "SELECT 1 FROM Accounts WHERE Password = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, hashedHash);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            return false;
        }
    }

    // 6. በፓስወርድ/ፒን ብቻ ሎጊን ለማድረግ
   // 6. በፓስወርድ/ፒን ብቻ ሎጊን ለማድረግ
public Account validateLoginWithOnlyPassword(String password) {
    // 1. ተጠቃሚው የጻፈውን ፓስወርድ ወደ SHA-256 መቀየር
    String hashedInput = hashPassword(password);
    
    // 2. በዳታቤዝ ውስጥ ያንን Hash መፈለግ (RTRIM ለጥንቃቄ ይጨመራል)
    String sql = "SELECT * FROM Accounts WHERE RTRIM(Password) = ?"; 
    
    try (Connection con = DatabaseConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, hashedInput); 
        
        try (ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                return mapResultSetToAccount(rs);
            }
        }
    } catch (SQLException e) {
        System.err.println("Login Error: " + e.getMessage());
    }
    return null;
}
    // 7. የአካውንት መረጃ በቁጥር ለመፈለግ
    public Account getAccount(String accNum) {
        String sql = "SELECT * FROM Accounts WHERE AccountNumber = ?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {
            pst.setString(1, accNum);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAccount(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Fetch Error: " + e.getMessage());
        }
        return null;
    }

    // 8. ሁሉንም አካውንቶች ለማምጣት
    // መስመር 106 አካባቢ ያለውን ሜተድ በዚህ ተካው
   public List<Account> getAllAccounts() {
        List<Account> list = new ArrayList<>();
        String sql = "SELECT * FROM Accounts ORDER BY CreatedAt DESC"; 
        try (Connection con = getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResultSetToAccount(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // 9. የገንዘብ መጠን ማስተካከያ (Update Balance)
    public boolean updateBalance(String accountNumber, double amount) {
        String sql = "UPDATE Accounts SET Balance = Balance + ? WHERE AccountNumber = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDouble(1, amount);
            pstmt.setString(2, accountNumber);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
 
   public boolean saveTransaction(String accNo, String type, double amount, String description) {
    // ማሳሰቢያ፡ እዚህ ጋር SenderAccount የሚለው ስም በዳታቤዝህ ካለው ጋር አንድ መሆኑን አረጋግጥ
    String sql = "INSERT INTO Transactions (SenderAccount, TransactionType, Amount, Description, TransactionDate) VALUES (?, ?, ?, ?, GETDATE())";
    
    try (Connection con = DatabaseConnection.getConnection(); 
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, accNo);
        pst.setString(2, type);
        pst.setDouble(3, amount);
        pst.setString(4, description);
        
        int result = pst.executeUpdate();
        return result > 0;
    } catch (SQLException e) {
        System.err.println("Transaction Save Error: " + e.getMessage());
        e.printStackTrace();
        return false;
    }
}

    // 11. የውስጥ ባንክ ትራንስፈር (በ double የተስተካከለ)
    public boolean transferMoney(String senderAcc, String receiverAcc, double amount) {
    Connection conn = null;
    try {
        conn = DatabaseConnection.getConnection();
        // 1. Transaction በራስ ሰር እንዳይጸድቅ መዝጋት (ለጥንቃቄ)
        conn.setAutoCommit(false);

        // 2. ከላኪው ላይ መቀነስ
        String sql1 = "UPDATE Accounts SET Balance = Balance - ? WHERE AccountNumber = ?";
        PreparedStatement ps1 = conn.prepareStatement(sql1);
        ps1.setDouble(1, amount);
        ps1.setString(2, senderAcc);
        int rows1 = ps1.executeUpdate();

        // 3. ለተቀባዩ መጨመር
        String sql2 = "UPDATE Accounts SET Balance = Balance + ? WHERE AccountNumber = ?";
        PreparedStatement ps2 = conn.prepareStatement(sql2);
        ps2.setDouble(1, amount);
        ps2.setString(2, receiverAcc);
        int rows2 = ps2.executeUpdate();

        // 4. ሁለቱም ከተሳኩ ብቻ ዳታቤዙ ላይ እንዲመዘገብ ማድረግ
        if (rows1 > 0 && rows2 > 0) {
            conn.commit();
            
            // 5. ትራንዛክሽኑን መመዝገብ (አዲሱን TransactionDAO በመጠቀም)
            new TransactionDAO().recordTransaction(senderAcc, receiverAcc, "Transfer", amount, "CBE Transfer");
            
            return true;
        } else {
            conn.rollback();
            return false;
        }
    } catch (SQLException e) {
        if (conn != null) try { conn.rollback(); } catch (SQLException ex) { }
        e.printStackTrace();
        return false;
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) { }
    }
}

    // 12. የውጭ ባንክ ትራንስፈር
    public boolean processExternalTransfer(String senderAcc, double amount, String bankName, String receiverAcc) {
        // ባላንሱን መቀነስ
        if (updateBalance(senderAcc, -amount)) {
            // ትራንዛክሽኑን መመዝገብ
            new TransactionDAO().recordTransaction(senderAcc, receiverAcc, "Other Bank", amount, "Transfer to " + bankName);
            return true;
        }
        return false;
    }

    private Account mapResultSetToAccount(ResultSet rs) throws SQLException {
    Account acc = new Account(
        rs.getString("AccountNumber"),
        rs.getString("AccountHolder"),
        rs.getString("PhoneNumber"),
        rs.getString("Email"),
        rs.getString("Address"),
        rs.getDouble("Balance")
     );
     // ሰዓቱን እና ፓስዎርዱንም አብሮ እንዲይዝ እናደርጋለን
     acc.setCreatedAt(rs.getTimestamp("CreatedAt"));
     acc.setPassword(rs.getString("Password"));
      return acc;
   }

    private void updateBalanceInTransaction(Connection conn, String accNo, double amt) throws SQLException {
        String sql = "UPDATE Accounts SET Balance = Balance + ? WHERE AccountNumber = ?";
        try (PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setDouble(1, amt);
            pst.setString(2, accNo);
            if (pst.executeUpdate() == 0) throw new SQLException("Update failed for: " + accNo);
        }
    }

    private void saveTransactionInTransaction(Connection conn, String accNo, String type, double amount, String desc) throws SQLException {
        String sql = "INSERT INTO Transactions (AccountNumber, TransactionType, Amount, Description, TransactionDate) VALUES (?, ?, ?, ?, GETDATE())";
        try (PreparedStatement pst = conn.prepareStatement(sql)) {
            pst.setString(1, accNo);
            pst.setString(2, type);
            pst.setDouble(3, amount);
            pst.setString(4, desc);
            pst.executeUpdate();
        }
    }
    public boolean updateAccount(Account acc, String hashedPass) {
    String sql;
    // ፓስወርድ መቀየር ከተፈለገ (hashedPass ባዶ ካልሆነ)
    if (hashedPass != null && !hashedPass.isEmpty()) {
        sql = "UPDATE Accounts SET AccountHolder = ?, PhoneNumber = ?, Email = ?, Address = ?, Password = ? WHERE AccountNumber = ?";
    } else {
        // ፓስወርድ መቀየር ካልተፈለገ Password ኮለምን አይነካም
        sql = "UPDATE Accounts SET AccountHolder = ?, PhoneNumber = ?, Email = ?, Address = ? WHERE AccountNumber = ?";
    }

    try (Connection con = DatabaseConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, acc.getAccountHolder());
        pst.setString(2, acc.getPhoneNumber());
        pst.setString(3, acc.getEmail());
        pst.setString(4, acc.getAddress());

        if (hashedPass != null && !hashedPass.isEmpty()) {
            pst.setString(5, hashedPass);
            pst.setString(6, acc.getAccountNumber());
        } else {
            pst.setString(5, acc.getAccountNumber());
        }
        
        return pst.executeUpdate() > 0;
    } catch (SQLException e) {
        e.printStackTrace();
        return false;
    }
}
    private String hashPassword(String password) {
    try {
        java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
        byte[] hash = md.digest(password.getBytes(java.nio.charset.StandardCharsets.UTF_8));
        StringBuilder hexString = new StringBuilder();
        for (byte b : hash) {
            String hex = Integer.toHexString(0xff & b);
            if (hex.length() == 1) hexString.append('0');
            hexString.append(hex);
        }
        return hexString.toString();
    } catch (Exception ex) { 
        return ""; 
    }
}

    private void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException e) { e.printStackTrace(); }
        }
    }
    public Vector<Vector> getAllTransactionsVector() {
    Vector<Vector> data = new Vector<>();
    // እዚህ ጋር በፎቶው ላይ ያየኋቸውን ትክክለኛ ስሞች ተጠቅሜያለሁ
    String sql = "SELECT ID, SenderAccount, ReceiverAccount, TransactionType, Amount, Description, TransactionDate FROM Transactions ORDER BY TransactionDate DESC";
    
    try (Connection con = DatabaseConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {
        
        while (rs.next()) {
            Vector row = new Vector();
            // ስሞቹን ከዳታቤዝህ (SSMS) ጋር አንድ አይነት አድርገናቸዋል
            row.add(rs.getInt("ID"));             
            row.add(rs.getString("SenderAccount"));  
            row.add(rs.getString("ReceiverAccount"));
            row.add(rs.getString("TransactionType"));        
            row.add(rs.getDouble("Amount"));      
            row.add(rs.getString("Description")); 
            row.add(rs.getTimestamp("TransactionDate"));
            
            // ለጊዜው ስሞቹን (SenderName/ReceiverName) ባዶ እንተዋቸው ወይም ዳታቤዝህ ላይ ካሉ ጨምር
            row.add("---"); // Sender Name
            row.add("---"); // Receiver Name
            
            data.add(row);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }
    return data;
}

   // ይህንን ሜተድ በፋይሉ መጨረሻ ላይ ካለው "UnsupportedOperationException" ይልቅ ተካው
public Account getAccountByNumber(String accNum) {
    String sql = "SELECT * FROM Accounts WHERE AccountNumber = ?";
    try (Connection con = DatabaseConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, accNum);
        try (ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                // ቀድሞ የሰራኸውን mapResultSetToAccount በመጠቀም ዳታውን ወደ Account ይቀይራል
                return mapResultSetToAccount(rs);
            }
        }
    } catch (SQLException e) {
        System.err.println("Error in getAccountByNumber: " + e.getMessage());
        e.printStackTrace();
    }
    return null; // ካልተገኘ null ይመልሳል
}
}