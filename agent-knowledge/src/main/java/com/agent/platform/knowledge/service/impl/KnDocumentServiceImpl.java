package com.agent.platform.knowledge.service.impl;
import com.agent.platform.knowledge.entity.KnDocument;
import com.agent.platform.knowledge.mapper.KnDocumentMapper;
import com.agent.platform.knowledge.service.KnDocumentService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class KnDocumentServiceImpl extends ServiceImpl<KnDocumentMapper, KnDocument> implements KnDocumentService {}
