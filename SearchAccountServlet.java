package com.bank.web;

import com.bank.db.AccountDAO;
import com.bank.model.Account;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SearchAccountServlet")
public class SearchAccountServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String accNo = request.getParameter("accNo");
        AccountDAO dao = new AccountDAO();
        
        Account acc = dao.getAccount(accNo);
        
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8"); // ለአማርኛ ስም ካለህ እንዲያነብ
        
        if (acc != null) {
            response.getWriter().write(acc.getAccountHolder());
        } else {
            response.getWriter().write("not_found");
        }
    }
}