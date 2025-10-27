package com.example.employeeManagement;

public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException( String message) {
        super(message);
    }
}
