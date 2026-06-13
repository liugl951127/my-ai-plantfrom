#!/usr/bin/env bash
# gen-knowledge.sh — 生成 agent-knowledge 模块（知识库 RAG）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-knowledge"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>com.baomidou</groupId>
            <artifactId>mybatis-plus-spring-boot3-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>co.elastic.clients</groupId>
            <artifactId>elasticsearch-java</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-nacos-discovery</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
        </dependency>
        <dependency>
            <groupId>org.redisson</groupId>
            <artifactId>redisson-spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>org.apache.tika</groupId>
            <artifactId>tika-core</artifactId>
        </dependency>
        <dependency>
            <groupId>org.apache.tika</groupId>
            <artifactId>tika-parsers-standard-package</artifactId>
        </dependency>
        <dependency>
            <groupId>cn.hutool</groupId>
            <artifactId>hutool-all</artifactId>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "知识库：文档 / 切片 / Embedding / 检索" "${DEPENDENCIES}"

write_application_class "${MODULE}" "KnowledgeApplication"
write_application_yml "${MODULE}" "9008" "  elasticsearch:
  uris: \${ES_URIS:http://127.0.0.1:9200}
  username: \${ES_USER:}
  password: \${ES_PASSWORD:}
"

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity" "${JAVA_DIR}/retriever" "${JAVA_DIR}/chunker"

# Entity
cat > "${JAVA_DIR}/entity/KnDocument.java" <<'EOF'
package com.agent.platform.knowledge.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("kn_document")
public class KnDocument {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long knowledgeBaseId;
    private String title;
    private String source;
    private String content;
    private String status;     // PENDING / PARSED / EMBEDDED / FAILED
    private LocalDateTime createTime;
    private Integer deleted;
}
EOF
log_ok "已写入 KnDocument.java"

cat > "${JAVA_DIR}/entity/KnChunk.java" <<'EOF'
package com.agent.platform.knowledge.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("kn_chunk")
public class KnChunk {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long documentId;
    private Integer seq;
    private String text;
    private String vectorId;   // ES doc id
}
EOF
log_ok "已写入 KnChunk.java"

# Chunker
cat > "${JAVA_DIR}/chunker/SlidingWindowChunker.java" <<'EOF'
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
EOF
log_ok "已写入 SlidingWindowChunker.java"

# Retriever
cat > "${JAVA_DIR}/retriever/EsHybridRetriever.java" <<'EOF'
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
EOF
log_ok "已写入 EsHybridRetriever.java"

# Service / Mapper / Controller
cat > "${JAVA_DIR}/mapper/KnDocumentMapper.java" <<'EOF'
package com.agent.platform.knowledge.mapper;

import com.agent.platform.knowledge.entity.KnDocument;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface KnDocumentMapper extends BaseMapper<KnDocument> {}
EOF
cat > "${JAVA_DIR}/service/KnDocumentService.java" <<'EOF'
package com.agent.platform.knowledge.service;
import com.agent.platform.knowledge.entity.KnDocument;
import com.baomidou.mybatisplus.extension.service.IService;
public interface KnDocumentService extends IService<KnDocument> {}
EOF
cat > "${JAVA_DIR}/service/impl/KnDocumentServiceImpl.java" <<'EOF'
package com.agent.platform.knowledge.service.impl;
import com.agent.platform.knowledge.entity.KnDocument;
import com.agent.platform.knowledge.mapper.KnDocumentMapper;
import com.agent.platform.knowledge.service.KnDocumentService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class KnDocumentServiceImpl extends ServiceImpl<KnDocumentMapper, KnDocument> implements KnDocumentService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

cat > "${JAVA_DIR}/controller/KnowledgeController.java" <<'EOF'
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
EOF
log_ok "已写入 KnowledgeController.java"

write_readme "${MODULE}" "知识库 RAG：文档 / 切片 / Embedding / 检索"

finish_gen "${MODULE}" "9008"
