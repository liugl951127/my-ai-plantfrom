package com.agent.platform.model.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("mdl_model")
public class MdlModel {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String provider;
    private String name;
    private String apiBase;
    private String apiKey;
    private Long priceInput;
    private Long priceOutput;
    private Integer status;
}
