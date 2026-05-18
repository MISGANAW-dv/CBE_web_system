package com.bank.web;

import com.bank.model.Account;
import com.bank.db.AccountDAO;
import com.bank.db.TransactionDAO;
import java.io.IOException;
// በ javax ፋንታ jakarta ተጠቀም
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/OtherBankServlet")
public class OtherBankServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Account currentUser = (Account) session.getAttribute("user");
        
        if (currentUser == null) {
            response.sendRedirect("index.html");
            return;
        }

        String bankName = request.getParameter("bankName");
        String receiverAcc = request.getParameter("receiverAcc");
        String amountStr = request.getParameter("amount");
        
        AccountDAO dao = new AccountDAO();
        TransactionDAO transDao = new TransactionDAO();

        try {
            double amount = Double.parseDouble(amountStr);

            // 1. የባላንስ ቫሊዴሽን
            if (amount <= 0 || amount > currentUser.getBalance()) {
                response.sendRedirect("other_bank.jsp?error=insufficient_balance");
                return;
            }

            // 2. ትራንዛክሽኑን ማካሄድ (External Transfer)
            if (dao.processExternalTransfer(currentUser.getAccountNumber(), amount, bankName, receiverAcc)) {
                
                // 3. ታሪክ መመዝገብ (BigDecimal ተወግዶ በቀጥታ amount እንዲገባ ተደርጓል)
                String description = "Transfer to " + bankName + " (" + receiverAcc + ")";
                transDao.recordTransaction(
                    currentUser.getAccountNumber(), 
                    receiverAcc, 
                    "Other Bank", 
                    amount, // እዚህ ጋር ነው የተስተካከለው
                    description
                );
                
                // የሴሽን ባላንስን አፕዴት ማድረግ
                currentUser.setBalance(currentUser.getBalance() - amount);
                session.setAttribute("user", currentUser); // ሴሽኑን ማደስ
                response.sendRedirect("dashboard.jsp?msg=success");
            } else {
                response.sendRedirect("other_bank.jsp?error=insufficient");
            }

        } catch (NumberFormatException e) {
            response.sendRedirect("other_bank.jsp?error=invalid_input");
        }
    }
}