package com.agent.platform.model.service;

import com.agent.platform.model.provider.LlmProvider;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Map;

@Service
public class ModelRouterService {
    private final List<LlmProvider> providers;
    public ModelRouterService(List<LlmProvider> providers) { this.providers = providers; }

    public LlmProvider route(String provider) {
        return providers.stream()
                .filter(p -> p.name().equalsIgnoreCase(provider))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("provider not found: " + provider));
    }
}
