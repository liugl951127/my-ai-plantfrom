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
