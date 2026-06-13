package com.agent.platform.knowledge.controller;

import com.agent.platform.common.R;
import com.agent.platform.knowledge.entity.KnDocument;
import com.agent.platform.knowledge.retriever.EsHybridRetriever;
import com.agent.platform.knowledge.service.KnDocumentService;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/knowledge")
public class KnowledgeController {
    private final KnDocumentService service;
    private final EsHybridRetriever retriever;

    public KnowledgeController(KnDocumentService service, EsHybridRetriever retriever) {
        this.service = service; this.retriever = retriever;
    }

    @GetMapping("/doc/list") public R<List<KnDocument>> list() { return R.ok(service.list()); }
    @PostMapping("/doc") public R<KnDocument> save(@RequestBody KnDocument d) { service.save(d); return R.ok(d); }

    @PostMapping("/search")
    public R<List<String>> search(@RequestBody Map<String, Object> body) {
        String q = (String) body.getOrDefault("query", "");
        int topK = (int) body.getOrDefault("topK", 5);
        return R.ok(retriever.retrieve(q, topK));
    }
}
