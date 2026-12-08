package com.example.erp;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.example.erp.mapper")
public class ErpApplication {
    public static void main(String[] args) { SpringApplication.run(ErpApplication.class, args); }
}
