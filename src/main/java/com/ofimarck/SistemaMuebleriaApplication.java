package com.ofimarck;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class SistemaMuebleriaApplication {

    public static void main(String[] args) {
        SpringApplication.run(SistemaMuebleriaApplication.class, args);
    }
}
