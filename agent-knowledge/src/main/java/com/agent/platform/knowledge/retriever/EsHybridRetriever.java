package com.agent.platform.knowledge.retriever;

import org.springframework.stereotype.Component;
import java.util.List;

/**
 * ES hybrid retriever (vector + BM25) 占位。
 */
@Component
public class EsHybridRetriever {
    public List<String> retrieve(String query, int topK) {
        return List.of("[stub retrieval for] " + query);
    }
}
