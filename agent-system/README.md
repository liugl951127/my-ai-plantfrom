# agent-system 系统管理服务

负责用户/角色/菜单/组织/字典等基础数据，端口默认 9002。

## 关键表
- sys_user / sys_role / sys_menu / sys_org / sys_dict / sys_user_role / sys_role_menu

## 关键接口
- `GET  /system/user/page?current&size&keyword`
- `POST /system/user`
- `POST /system/user/{id}/reset-password?newPassword=`
- `GET  /system/role/list`
- `GET  /system/menu/tree`

## 启动
```bash
cd scripts && ./start-all.sh system
```
