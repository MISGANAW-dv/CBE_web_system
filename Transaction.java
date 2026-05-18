package com.bank.model;

import java.sql.Timestamp;

/**
 * ይህ ክላስ የአንድን ግብይት (Transaction) መረጃ ለመያዝ ያገለግላል።
 */
public class Transaction {
    private String senderAccount;
    private String receiverAccount;
    private String receiverName;
    private String transactionType;
    private double amount;
    private Timestamp transactionDate;

    // Default Constructor
    public Transaction() {}

    // Getters and Setters
    public String getSenderAccount() { return senderAccount; }
    public void setSenderAccount(String senderAccount) { this.senderAccount = senderAccount; }

    public String getReceiverAccount() { return receiverAccount; }
    public void setReceiverAccount(String receiverAccount) { this.receiverAccount = receiverAccount; }

    public String getReceiverName() { return receiverName; }
    public void setReceiverName(String receiverName) { this.receiverName = receiverName; }

    public String getTransactionType() { return transactionType; }
    public void setTransactionType(String transactionType) { this.transactionType = transactionType; }

    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }

    public Timestamp getTransactionDate() { return transactionDate; }
    public void setTransactionDate(Timestamp transactionDate) { this.transactionDate = transactionDate; }
}