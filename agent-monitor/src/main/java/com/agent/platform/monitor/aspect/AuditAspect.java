package com.agent.platform.monitor.aspect;

import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.stereotype.Component;

/**
 * 审计切面骨架：拦截 @Audit 注解的方法。
 */
@Aspect
@Component
public class AuditAspect {
    @Around("@annotation(com.agent.platform.monitor.aspect.Audit)")
    public Object around(ProceedingJoinPoint pjp) throws Throwable {
        long start = System.currentTimeMillis();
        try {
            Object ret = pjp.proceed();
            // TODO: 写审计日志
            return ret;
        } catch (Throwable t) {
            // TODO: 写失败审计
            throw t;
        } finally {
            // System.out.println("audit took " + (System.currentTimeMillis() - start) + "ms");
        }
    }
}
