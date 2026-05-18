package com.bank.web;

import com.bank.db.AccountDAO;
import com.bank.model.Account;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. ከ HTML ፎርም ላይ 'password' የሚለውን ዳታ መቀበል (ስሙ መገጠሙን አረጋግጥ)
        String inputPassword = request.getParameter("password");

        // 2. ባዶ መሆኑን ቼክ ማድረግ
        if (inputPassword == null || inputPassword.trim().isEmpty()) {
            response.sendRedirect("index.html?error=empty");
            return;
        }

        // 3. የአድሚን ሎጂክ (ለሙከራ "123" ከሆነ ወደ Admin Dashboard)
        if (inputPassword.equals("123")) {
            response.sendRedirect("admin_dashboard.jsp"); 
            return;
        }

        // 4. ከመደበኛ ተጠቃሚ ዳታቤዝ ጋር ማወዳደር
        AccountDAO dao = new AccountDAO();
        // በ AccountDAO ውስጥ ያለው ሜተድ Password (በካፒታል P) ተጠቅሞ እንደሚፈልግ እርግጠኛ ሁን
        Account user = dao.validateLoginWithOnlyPassword(inputPassword);

        if (user != null) {
            // ሎጊን ከተሳካ ሴሽን (Session) መፍጠር እና ወደ ዳሽቦርድ መላክ
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            response.sendRedirect("dashboard.jsp");
        } else {
            // ካልተሳካ ወደ ሎጊን ገጽ ስህተት ይዞ ይመለሳል
            response.sendRedirect("index.html?error=incorrect");
        }
    }
}