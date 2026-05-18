package com.bank.web;

import com.bank.model.Account;
import com.bank.db.AccountDAO;
import com.bank.db.TransactionDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CBEBirrServlet")
public class CBEBirrServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Account user = (Account) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("index.html");
            return;
        }

        String phone = request.getParameter("phone");
        String amountStr = request.getParameter("amount");
        
        AccountDAO dao = new AccountDAO();
        TransactionDAO transDao = new TransactionDAO();

        try {
            double amount = Double.parseDouble(amountStr);

            // 1. የ 10 ዲጂት ስልክ ቁጥር ቫሊዴሽን (09...)
            if (phone == null || !phone.startsWith("09") || phone.length() != 10) {
                response.sendRedirect("cbe_birr.jsp?error=invalid_phone");
                return;
            }

            // የባላንስ ቫሊዴሽን
            if (amount <= 0 || amount > user.getBalance()) {
                response.sendRedirect("cbe_birr.jsp?error=invalid_amount");
                return;
            }

            // 2. ዳታቤዝ አፕዴት እና ትራንዛክሽን መመዝገብ
            if (dao.updateBalance(user.getAccountNumber(), -amount)) {
                
                String description = "CBE Birr Transfer to " + phone;
                
                transDao.recordTransaction(
                    user.getAccountNumber(), 
                    "CBE Birr Wallet", 
                    "CBE Birr", 
                    amount, 
                    description
                );
                
                // ሴሽኑን በአዲሱ ባላንስ ማደስ
                user.setBalance(user.getBalance() - amount);
                session.setAttribute("user", user);
                
                // ወደ ዳሽቦርድ በመልእክት መላክ
                response.sendRedirect("dashboard.jsp?msg=success");
            } else {
                response.sendRedirect("cbe_birr.jsp?error=failed");
            }

        } catch (NumberFormatException e) {
            response.sendRedirect("cbe_birr.jsp?error=input_error");
        }
    }
}