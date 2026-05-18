package com.bank.web;

import com.bank.model.Account;
import com.bank.db.AccountDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/AirtimeServlet")
public class AirtimeServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Account user = (Account) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("index.html");
            return;
        }

        // 1. መረጃዎችን ከፎርሙ መቀበል
        String phone = request.getParameter("phone");
        String operator = request.getParameter("operator");
        String amountStr = request.getParameter("amount");

        // *** አዲስ የተጨመረ፡ ስልኩን ከ 09... ወደ +251... ለመቀየር ***
        if (phone != null && phone.startsWith("0")) {
            phone = "+251" + phone.substring(1);
        }

        try {
            if (amountStr == null || amountStr.isEmpty()) {
                response.sendRedirect("airtime.jsp?error=invalid_amount");
                return;
            }
            
            double amount = Double.parseDouble(amountStr);
            AccountDAO dao = new AccountDAO();

            // 2. የሒሳብ መጠንን መፈተሽ
            if (amount <= 0) {
                response.sendRedirect("airtime.jsp?error=invalid_amount");
                return;
            }

            if (amount > user.getBalance()) {
                // ብር ሲያንስ ወደ Dashboard እንዲመለስ ተደርጓል
                response.sendRedirect("dashboard.jsp?error=insufficient");
                return;
            }

            // 3. ዳታቤዝ ላይ መቀነስ
            boolean isUpdated = dao.updateBalance(user.getAccountNumber(), -amount);
            
            if (isUpdated) {
                // ለታሪክ መመዝገቢያ የሚሆን መግለጫ (Description)
                String desc = "Airtime " + operator + " for " + phone;
                
                // 4. ታሪክ መመዝገብ
                boolean historySaved = dao.saveTransaction(
                    user.getAccountNumber(), 
                    "Airtime", 
                    amount, 
                    desc
                );
                
                if (historySaved) {
                    // የሴሽኑን ባላንስ ማደስ
                    user.setBalance(user.getBalance() - amount);
                    // ስኬታማ ሲሆን ወደ Dashboard
                    response.sendRedirect("dashboard.jsp?msg=success");
                } else {
                    response.sendRedirect("dashboard.jsp?error=history_failed");
                }
            } else {
                response.sendRedirect("dashboard.jsp?error=db_failed");
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect("airtime.jsp?error=invalid_amount");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard.jsp?error=unknown");
        }
    }
}