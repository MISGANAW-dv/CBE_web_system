package com.bank.web;

import com.bank.db.AccountDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Vector;

@WebServlet("/TransactionHistoryServlet")
public class TransactionHistoryServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            AccountDAO dao = new AccountDAO();
            // ዳታውን ከዳታቤዝ በ Vector መልክ ማምጣት
            Vector<Vector> transactions = dao.getAllTransactionsVector();
            
            // ለ JSP ገጹ ዳታውን በ "transactionData" ስም መላክ
            request.setAttribute("transactionData", transactions);
            request.getRequestDispatcher("transaction_history.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin_dashboard.jsp?error=LoadFailed");
        }
    }
}