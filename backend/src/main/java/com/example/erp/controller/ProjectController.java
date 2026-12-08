package com.example.erp.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.*;
import com.example.erp.entity.ErpProject;
import com.example.erp.mapper.ProjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/api/v1/projects")
public class ProjectController {
    private final ProjectMapper projects;
    public ProjectController(ProjectMapper p){projects=p;}
    @GetMapping public ApiResponse<?> list(@RequestParam(defaultValue="1") long page,@RequestParam(defaultValue="20") long size,HttpServletRequest r){return ApiResponse.ok(projects.selectPage(com.baomidou.mybatisplus.extension.plugins.pagination.Page.of(Math.max(1,page),Math.min(100,Math.max(1,size))),new QueryWrapper<ErpProject>().orderByDesc("id")),trace(r));}
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
