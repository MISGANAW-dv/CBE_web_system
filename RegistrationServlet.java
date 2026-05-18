package com.bank.web;

import com.bank.db.AccountDAO;
import com.bank.model.Account;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

@WebServlet("/RegistrationServlet")
public class RegistrationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        // 1. መጀመሪያ ሁሉንም መረጃዎች ከ JSP ተቀበል (ቅደም ተከተሉ አስፈላጊ ነው)
        String accNum = request.getParameter("accNum") != null ? request.getParameter("accNum").trim() : "";
        String name = request.getParameter("fullName") != null ? request.getParameter("fullName").trim() : "";
        String phone = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";
        String email = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
        String address = request.getParameter("address") != null ? request.getParameter("address").trim() : "";
        String balanceStr = request.getParameter("balance") != null ? request.getParameter("balance").trim() : "100";
        String password = request.getParameter("password") != null ? request.getParameter("password").trim() : "";

        // 2. ስልክ ቁጥሩን አስተካክል (09... እንዲሆን)
        phone = phone.replaceAll("\\s+|-|_", "");
        if (phone.startsWith("9") && phone.length() == 9) {
            phone = "0" + phone;
        }

        AccountDAO dao = new AccountDAO();

        // 3. ማረጋገጫዎች (Validation) - አሁን ሁሉም ቫሪያብሎች ከላይ ስለተፈጠሩ ስህተት አይመጣም
        
        // ስም ላይ ፊደል ብቻ መሆኑን ማረጋገጥ
        if (!name.matches("[a-zA-Z\\s]+")) {
            forwardError(request, response, "Full Name must contain letters only!", "fullName", accNum, name, phone, email, address);
            return;
        }

        // ስልክ ቁጥሩ በትክክል 10 ዲጂት መሆኑን ማረጋገጥ
        if (phone.length() != 10) {
            forwardError(request, response, "Phone number must be 10 digits starting with 09!", "phone", accNum, name, phone, email, address);
            return;
        }

        // በዳታቤዝ ውስጥ ቀድሞ መኖራቸውን ማረጋገጥ
        if (dao.isAccountExists(accNum)) {
            forwardError(request, response, "Account Number already exists!", "accNum", accNum, name, phone, email, address);
            return;
        }
        if (dao.isPhoneNumberExists(phone)) {
            forwardError(request, response, "Phone Number already registered!", "phone", accNum, name, phone, email, address);
            return;
        }
        if (dao.isEmailExists(email)) {
            forwardError(request, response, "Email Address already registered!", "email", accNum, name, phone, email, address);
            return;
        }

        // ፒን ቀድሞ መኖሩን ማረጋገጥ
        String hashedPass = hashPassword(password);
        if (dao.isPasswordExists(hashedPass)) {
            forwardError(request, response, "This PIN is already in use!", "password", accNum, name, phone, email, address);
            return;
        }

        // 4. ዳታቤዝ ላይ ማስቀመጥ
        try {
            double balance = Double.parseDouble(balanceStr);
            Account newAcc = new Account(accNum, name, phone, email, address, balance);

            if (dao.saveAccount(newAcc, hashedPass)) {
                response.sendRedirect("admin_dashboard.jsp?status=success");
            } else {
                forwardError(request, response, "Database Error: Could not save the account.", "general", accNum, name, phone, email, address);
            }
        } catch (NumberFormatException e) {
            forwardError(request, response, "Invalid balance amount!", "balance", accNum, name, phone, email, address);
        } catch (Exception ex) {
            forwardError(request, response, "Error: " + ex.getMessage(), "general", accNum, name, phone, email, address);
        }
    }

    private void forwardError(HttpServletRequest request, HttpServletResponse response, String msg, String field,
                             String acc, String name, String phone, String email, String addr) 
                             throws ServletException, IOException {
        request.setAttribute("errorMessage", msg);
        request.setAttribute("errorField", field);
        request.setAttribute("pAcc", acc);
        request.setAttribute("pName", name);
        request.setAttribute("pPhone", phone);
        request.setAttribute("pEmail", email);
        request.setAttribute("pAddr", addr);
        request.getRequestDispatcher("registration.jsp").forward(request, response);
    }

    private String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder hexString = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (Exception ex) { return ""; }
    }
}