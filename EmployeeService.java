package com.example.employeeManagement;


import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class EmployeeService {

    @Autowired
    public EmployeeRepository employeeRepository;

    public List<Employee> getAll(){
        return employeeRepository.findAll();
    }

    public Employee save(Employee emp){
        return employeeRepository.save(emp);
    }

    public void delete(Long id){
        employeeRepository.deleteById(id);

    }

    public Employee findById(Long id){
        return employeeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Employee Not Found"));

    }
}
