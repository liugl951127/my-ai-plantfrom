package com.agent.platform.model.controller;

import com.agent.platform.common.R;
import com.agent.platform.model.provider.LlmProvider;
import com.agent.platform.model.service.ModelRouterService;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Flux;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/model")
public class ModelController {
    private final ModelRouterService router;
    public ModelController(ModelRouterService router) { this.router = router; }

    @PostMapping("/chat")
    public R<String> chat(@RequestBody Map<String, Object> body) {
        LlmProvider p = router.route((String) body.get("provider"));
        @SuppressWarnings("unchecked")
        List<Map<String, String>> msgs = (List<Map<String, String>>) body.get("messages");
        return R.ok(p.chat((String) body.get("model"), msgs, body));
    }

    @PostMapping("/chat/stream")
    public Flux<String> chatStream(@RequestBody Map<String, Object> body) {
        LlmProvider p = router.route((String) body.get("provider"));
        @SuppressWarnings("unchecked")
        List<Map<String, String>> msgs = (List<Map<String, String>>) body.get("messages");
        return p.chatStream((String) body.get("model"), msgs, body);
    }
}
