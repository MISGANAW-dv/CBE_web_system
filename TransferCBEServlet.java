package com.bank.web;

import com.bank.model.Account;
import com.bank.db.AccountDAO;
import java.io.IOException;
// በ javax ፋንታ jakarta ተጠቀም
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/TransferCBEServlet")
public class TransferCBEServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Account sender = (Account) session.getAttribute("user");
        
        // 1. ተጠቃሚው Login ማድረጉን ማረጋገጥ
        if (sender == null) {
            response.sendRedirect("index.html");
            return;
        }

        String receiverAcc = request.getParameter("receiverAcc");
        String amountStr = request.getParameter("amount");
        
        AccountDAO dao = new AccountDAO();
        
        try {
            double amount = Double.parseDouble(amountStr);
            
            // 2. ራስን መላክ መከልከል (Self-transfer check)
            if (sender.getAccountNumber().equals(receiverAcc)) {
                response.sendRedirect("transfer_cbe.jsp?error=self_transfer");
                return;
            }

            // 3. በቂ ገንዘብ መኖሩን ማረጋገጥ
            if (amount > sender.getBalance()) {
                response.sendRedirect("transfer_cbe.jsp?error=low_balance");
                return;
            }

            // 4. ተቀባይ አካውንት በዳታቤዝ ውስጥ መኖሩን ማረጋገጥ
            Account receiver = dao.getAccount(receiverAcc);
            if (receiver == null) {
                response.sendRedirect("transfer_cbe.jsp?error=not_found");
                return;
            }

            // 5. የገንዘብ ዝውውሩን ማከናወን
            // ማሳሰቢያ፡ ይህ ሜተድ በ AccountDAO ውስጥ መቀነስን፣ መደመርን እና ትራንዛክሽን መመዝገብን መያዝ አለበት
            if (dao.transferMoney(sender.getAccountNumber(), receiverAcc, amount)) {
                
                // 6. የሴሽኑን ባላንስ (Session Balance) በአዲሱ ማደስ
sender.setBalance(sender.getBalance() - amount);
session.setAttribute("user", sender);

// ማስተካከያ፡ msg=success መሆን አለበት (ከ dashboard.jsp ጋር እንዲዛመድ)
response.sendRedirect("dashboard.jsp?msg=success");
            } else {
                response.sendRedirect("transfer_cbe.jsp?error=system_error");
            }

        } catch (NumberFormatException e) {
            // ቁጥር ካልሆነ (Invalid Input)
            response.sendRedirect("transfer_cbe.jsp?error=invalid_input");
        } catch (Exception e) {
            // ሌላ ያልታሰበ ስህተት ካጋጠመ
            response.sendRedirect("transfer_cbe.jsp?error=system_error");
        }
    }
}