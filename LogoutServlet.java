package com.bank.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Servlet implementation class LogoutServlet
 * This servlet handles user logout by invalidating the current session.
 */
@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. ያለውን ሴሽን መያዝ (ካለ ብቻ)
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            // 2. ሴሽኑን ማጥፋት (ሁሉንም ዳታ ከሜሞሪ ይሰርዛል)
            session.invalidate();
        }

        // 3. ወደ መግቢያ ገጽ (Login page) መመለስ
        // ማሳሰቢያ፡ index.html ወይም index.jsp እንደ ፕሮጀክትህ ስም አስተካክለው
        response.sendRedirect(request.getContextPath() + "/index.html");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Post request ቢመጣ ወደ doGet እንዲመራ ማድረግ
        doGet(request, response);
    }
}