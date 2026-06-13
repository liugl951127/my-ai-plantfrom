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
