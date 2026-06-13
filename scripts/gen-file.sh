#!/usr/bin/env bash
# gen-file.sh — 生成 agent-file 模块（文件 / 对象存储）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-file"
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
            <groupId>io.minio</groupId>
            <artifactId>minio-java</artifactId>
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
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "文件 / 对象存储服务 (MinIO)" "${DEPENDENCIES}"

write_application_class "${MODULE}" "FileApplication"
write_application_yml "${MODULE}" "9010" "minio:
  endpoint: \${MINIO_ENDPOINT:http://127.0.0.1:9000}
  accessKey: \${MINIO_ACCESS_KEY:minioadmin}
  secretKey: \${MINIO_SECRET_KEY:minioadmin}
  bucket: \${MINIO_BUCKET:my-ai-plantfrom}
"

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity" "${JAVA_DIR}/storage"

# Entity
cat > "${JAVA_DIR}/entity/FileObject.java" <<'EOF'
package com.agent.platform.file.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("file_object")
public class FileObject {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String name;
    private String originalName;
    private String contentType;
    private Long size;
    private String bucket;
    private String objectKey;
    private String url;
    private String bizType;     // avatar / doc / vector / weight
    private String sha256;
    private Long uploaderId;
    private LocalDateTime createTime;
    private Integer deleted;
}
EOF
log_ok "已写入 FileObject.java"

# MinIO 存储
cat > "${JAVA_DIR}/storage/MinIoStorage.java" <<'EOF'
package com.agent.platform.file.storage;

import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import jakarta.annotation.PostConstruct;
import java.io.InputStream;

/**
 * MinIO 存储骨架。
 */
@Component
public class MinIoStorage {
    @Value("${minio.endpoint}") private String endpoint;
    @Value("${minio.accessKey}") private String accessKey;
    @Value("${minio.secretKey}") private String secretKey;
    @Value("${minio.bucket}") private String bucket;

    private MinioClient client;

    @PostConstruct
    public void init() {
        this.client = MinioClient.builder().endpoint(endpoint).credentials(accessKey, secretKey).build();
    }

    public String put(String objectKey, InputStream in, long size, String contentType) throws Exception {
        client.putObject(PutObjectArgs.builder().bucket(bucket).object(objectKey).stream(in, size, -1).contentType(contentType).build());
        return endpoint + "/" + bucket + "/" + objectKey;
    }

    public void remove(String objectKey) throws Exception {
        client.removeObject(RemoveObjectArgs.builder().bucket(bucket).object(objectKey).build());
    }
}
EOF
log_ok "已写入 MinIoStorage.java"

# Service / Mapper / Controller
cat > "${JAVA_DIR}/mapper/FileObjectMapper.java" <<'EOF'
package com.agent.platform.file.mapper;
import com.agent.platform.file.entity.FileObject;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface FileObjectMapper extends BaseMapper<FileObject> {}
EOF
cat > "${JAVA_DIR}/service/FileObjectService.java" <<'EOF'
package com.agent.platform.file.service;
import com.agent.platform.file.entity.FileObject;
import com.baomidou.mybatisplus.extension.service.IService;
public interface FileObjectService extends IService<FileObject> {}
EOF
cat > "${JAVA_DIR}/service/impl/FileObjectServiceImpl.java" <<'EOF'
package com.agent.platform.file.service.impl;
import com.agent.platform.file.entity.FileObject;
import com.agent.platform.file.mapper.FileObjectMapper;
import com.agent.platform.file.service.FileObjectService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class FileObjectServiceImpl extends ServiceImpl<FileObjectMapper, FileObject> implements FileObjectService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

cat > "${JAVA_DIR}/controller/FileController.java" <<'EOF'
package com.agent.platform.file.controller;

import com.agent.platform.common.R;
import com.agent.platform.file.entity.FileObject;
import com.agent.platform.file.service.FileObjectService;
import com.agent.platform.file.storage.MinIoStorage;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.util.UUID;

@RestController
@RequestMapping("/api/file")
public class FileController {
    private final FileObjectService service;
    private final MinIoStorage storage;

    public FileController(FileObjectService service, MinIoStorage storage) {
        this.service = service; this.storage = storage;
    }

    @GetMapping("/list") public R<Object> list() { return R.ok(service.list()); }

    @PostMapping("/upload")
    public R<FileObject> upload(@RequestParam("file") MultipartFile file) {
        String key = "uploads/" + UUID.randomUUID() + "-" + file.getOriginalFilename();
        try {
            String url = storage.put(key, file.getInputStream(), file.getSize(), file.getContentType());
            FileObject obj = new FileObject();
            obj.setName(file.getName());
            obj.setOriginalName(file.getOriginalFilename());
            obj.setContentType(file.getContentType());
            obj.setSize(file.getSize());
            obj.setObjectKey(key);
            obj.setUrl(url);
            service.save(obj);
            return R.ok(obj);
        } catch (Exception e) {
            return R.fail("upload failed: " + e.getMessage());
        }
    }
}
EOF
log_ok "已写入 FileController.java"

write_readme "${MODULE}" "文件 / 对象存储服务 (MinIO)"

finish_gen "${MODULE}" "9010"
