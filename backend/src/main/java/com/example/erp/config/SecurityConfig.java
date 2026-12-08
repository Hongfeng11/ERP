package com.example.erp.config;

import com.example.erp.common.ApiResponse;
import com.example.erp.common.TraceIdFilter;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.MediaType;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.security.web.context.SecurityContextHolderFilter;
import com.baomidou.mybatisplus.annotation.DbType;
import com.baomidou.mybatisplus.extension.plugins.MybatisPlusInterceptor;
import com.baomidou.mybatisplus.extension.plugins.inner.PaginationInnerInterceptor;

@Configuration @EnableWebSecurity @EnableMethodSecurity
public class SecurityConfig {
    @Bean PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(); }
    @Bean MybatisPlusInterceptor mybatisPlusInterceptor() { MybatisPlusInterceptor i=new MybatisPlusInterceptor();i.addInnerInterceptor(new PaginationInnerInterceptor(DbType.MYSQL));return i; }
    @Bean TraceIdFilter traceIdFilter() { return new TraceIdFilter(); }
    @Bean SecurityFilterChain securityFilterChain(HttpSecurity http,JwtService jwt,ObjectMapper mapper,TraceIdFilter trace) throws Exception {
        http.csrf(c->c.disable()).sessionManagement(s->s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
          .authorizeHttpRequests(a->a.requestMatchers("/api/v1/auth/login").permitAll().anyRequest().authenticated())
          .exceptionHandling(e->e.authenticationEntryPoint((req,res,ex)->{res.setStatus(401);res.setContentType(MediaType.APPLICATION_JSON_VALUE);mapper.writeValue(res.getOutputStream(),ApiResponse.error(40101,"未登录或登录已过期",(String)req.getAttribute(TraceIdFilter.ATTRIBUTE)));})
             .accessDeniedHandler((req,res,ex)->{res.setStatus(403);res.setContentType(MediaType.APPLICATION_JSON_VALUE);mapper.writeValue(res.getOutputStream(),ApiResponse.error(40301,"无权限",(String)req.getAttribute(TraceIdFilter.ATTRIBUTE)));}))
          .addFilterBefore(trace,SecurityContextHolderFilter.class).addFilterBefore(new JwtAuthFilter(jwt),UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }
}
