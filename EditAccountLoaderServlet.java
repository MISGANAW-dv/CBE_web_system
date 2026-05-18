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

@WebServlet("/EditAccountLoaderServlet")
public class EditAccountLoaderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String accNum = request.getParameter("accNum");
        try {
            AccountDAO dao = new AccountDAO();
            Account account = dao.getAccountByNumber(accNum); 
            
            if (account != null) {
                request.setAttribute("account", account);
                request.getRequestDispatcher("edit_account.jsp").forward(request, response);
            } else {
                response.sendRedirect("admin_dashboard.jsp?error=AccountNotFound");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin_dashboard.jsp?error=" + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String accNum = request.getParameter("accNum");
        String name = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String password = request.getParameter("password");

        try {
            AccountDAO dao = new AccountDAO();

            // 1. Email Validation (@gmail.com ብቻ)
            if (email == null || !email.toLowerCase().endsWith("@gmail.com")) {
                request.setAttribute("error", "Only @gmail.com email addresses are allowed!");
                retry(request, response, accNum);
                return;
            }

            // 2. Phone Number Validation & Formatting
            // ከፊት ያለውን +251 አጥፍተን በ 0 እንዲተካ እናደርጋለን
            if (phone != null) {
                phone = phone.trim().replaceAll("\\s+", ""); // space ካለ ማጥፋት
                if (phone.startsWith("+251")) {
                    phone = "0" + phone.substring(4);
                } else if (phone.startsWith("251")) {
                    phone = "0" + phone.substring(3);
                }
            }

            // ስልኩ 09 መጀመሩንና 10 ዲጂት መሆኑን ቼክ ማድረግ
            if (phone == null || !phone.matches("^09\\d{8}$")) {
                request.setAttribute("error", "Phone must start with +2519 or 09 and be 10 digits total!");
                retry(request, response, accNum);
                return;
            }

            // 3. Password (PIN) Validation (ባዶ ካልሆነ የግድ 4 ቁጥር መሆን አለበት)
            String hashedPass = null;
            if (password != null && !password.trim().isEmpty()) {
                if (!password.matches("^\\d{4}$")) {
                    request.setAttribute("error", "Security PIN must be exactly 4 digits!");
                    retry(request, response, accNum);
                    return;
                }
                hashedPass = hashPassword(password);
                 if (dao.isPasswordExists(hashedPass)) {
            forwardError(request, response, "This PIN is already in use!", "password", accNum, name, phone, email, address);
            return;
        }
            }

            // 4. Update Logic
            Account accountToUpdate = new Account();
            accountToUpdate.setAccountNumber(accNum); 
            accountToUpdate.setAccountHolder(name);
            accountToUpdate.setPhoneNumber(phone);
            accountToUpdate.setEmail(email);
            accountToUpdate.setAddress(address);

            if (dao.updateAccount(accountToUpdate, hashedPass)) {
                response.sendRedirect("admin_dashboard.jsp?status=updated");
            } else {
                request.setAttribute("error", "Update failed! Phone or Email might already be in use.");
                retry(request, response, accNum);
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin_dashboard.jsp?error=" + e.getMessage());
        }
    }

    private void retry(HttpServletRequest request, HttpServletResponse response, String accNum) 
            throws ServletException, IOException {
        try {
            AccountDAO dao = new AccountDAO();
            Account account = dao.getAccountByNumber(accNum);
            request.setAttribute("account", account);
            request.getRequestDispatcher("edit_account.jsp").forward(request, response);
        } catch (Exception e) {
            response.sendRedirect("admin_dashboard.jsp?error=RetryFailed");
        }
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
        } catch (Exception ex) {
            return null;
        }
    }

    private void forwardError(HttpServletRequest request, HttpServletResponse response, String this_PIN_is_already_in_use, String password, String accNum, String name, String phone, String email, String address) {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }
}