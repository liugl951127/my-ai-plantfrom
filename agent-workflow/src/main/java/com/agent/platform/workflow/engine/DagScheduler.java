package com.agent.platform.workflow.engine;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 简单 DAG 调度器骨架：
 * 1) 解析 dagJson (nodes, edges)
 * 2) 拓扑排序
 * 3) 按顺序执行每个节点 (此处仅占位)
 */
@Component
public class DagScheduler {
    private final ObjectMapper mapper = new ObjectMapper();
    private final Map<Long, String> status = new ConcurrentHashMap<>();

    public List<Long> topoSort(String dagJson) throws Exception {
        JsonNode root = mapper.readTree(dagJson);
        Map<Long, List<Long>> graph = new HashMap<>();
        Map<Long, Integer> indeg = new HashMap<>();
        for (JsonNode n : root.path("nodes")) {
            Long id = n.path("id").asLong();
            graph.put(id, new ArrayList<>());
            indeg.put(id, 0);
        }
        for (JsonNode e : root.path("edges")) {
            Long from = e.path("from").asLong();
            Long to = e.path("to").asLong();
            graph.get(from).add(to);
            indeg.merge(to, 1, Integer::sum);
        }
        Deque<Long> q = new ArrayDeque<>();
        indeg.forEach((k, v) -> { if (v == 0) q.add(k); });
        List<Long> order = new ArrayList<>();
        while (!q.isEmpty()) {
            Long u = q.poll();
            order.add(u);
            for (Long v : graph.get(u)) {
                if (indeg.merge(v, -1, Integer::sum) == 0) q.add(v);
            }
        }
        return order;
    }
}
