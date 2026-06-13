package com.agent.platform.file.service.impl;
import com.agent.platform.file.entity.FileObject;
import com.agent.platform.file.mapper.FileObjectMapper;
import com.agent.platform.file.service.FileObjectService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class FileObjectServiceImpl extends ServiceImpl<FileObjectMapper, FileObject> implements FileObjectService {}
