package com.bank.model;

import java.sql.Timestamp;

public class Account {
    private String accountNumber;
    private String accountHolder;
    private String phoneNumber;
    private String email;
    private String address;
    private double balance;
    private String password;   // ለሎጊን እና ለምዝገባ አስፈላጊ ነው
    private Timestamp createdAt; // ዳሽቦርድ ላይ ሰዓቱን ለማሳየት

    // 1. ባዶ ኮንስትራክተር (ለ DAO ምቹ እንዲሆን)
    public Account() {}

    // 2. የተሟላ መረጃ የሚቀበል ኮንስትራክተር
    public Account(String accountNumber, String accountHolder, String phoneNumber, 
                   String email, String address, double balance) {
        this.accountNumber = accountNumber;
        this.accountHolder = accountHolder;
        this.phoneNumber = phoneNumber;
        this.email = email;
        this.address = address;
        this.balance = balance;
    }

    // --- Getters ---
    public String getAccountNumber() { return accountNumber; }
    public String getAccountHolder() { return accountHolder; }
    public String getPhoneNumber() { return phoneNumber; }
    public String getEmail() { return email; }
    public String getAddress() { return address; }
    public double getBalance() { return balance; }
    public String getPassword() { return password; }
    public Timestamp getCreatedAt() { return createdAt; }

    // --- Setters ---
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }
    public void setAccountHolder(String accountHolder) { this.accountHolder = accountHolder; }
    public void setPhoneNumber(String phoneNumber) { this.phoneNumber = phoneNumber; }
    public void setEmail(String email) { this.email = email; }
    public void setAddress(String address) { this.address = address; }
    public void setBalance(double balance) { this.balance = balance; }
    public void setPassword(String password) { this.password = password; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    /**
     * Dashboard ላይ ስሙን በቀጥታ ለመጥራት እንዲረዳ
     */
    public String getAccountHolderName() {
        return accountHolder; 
    }
}