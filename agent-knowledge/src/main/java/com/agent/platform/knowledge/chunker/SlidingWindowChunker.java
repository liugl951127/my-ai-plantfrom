package com.agent.platform.knowledge.chunker;

import org.springframework.stereotype.Component;
import java.util.ArrayList;
import java.util.List;

/**
 * 简单滑动窗口分块。
 */
@Component
public class SlidingWindowChunker {
    public List<String> chunk(String text, int size, int overlap) {
        List<String> out = new ArrayList<>();
        if (text == null || text.isEmpty()) return out;
        for (int i = 0; i < text.length(); i += (size - overlap)) {
            int end = Math.min(i + size, text.length());
            out.add(text.substring(i, end));
            if (end == text.length()) break;
        }
        return out;
    }
}
