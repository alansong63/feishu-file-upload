# 飞书 API 参考文档

## 图片上传 API

### 基本信息

- **端点**: `POST https://open.feishu.cn/open-apis/im/v1/images`
- **文档**: https://open.feishu.cn/document/uAjLw4CM/ukTMukTMukTM/reference/im-v1/image/create

### 请求参数

```
Content-Type: multipart/form-data

参数:
- image: 图片文件（必填）
- image_type: 图片类型，可选值：
  - message: 发送消息（默认）
  - avatar: 头像
```

### 响应示例

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "image_key": "img_v3_02vj_xxxxx"
  }
}
```

### 限制

| 项目 | 限制 |
|------|------|
| 文件大小 | ≤ 10MB |
| 格式 | JPEG, PNG, WEBP, GIF, TIFF, BMP, ICO |
| 频率 | 取决于应用权限 |

---

## 文件上传 API

### 基本信息

- **端点**: `POST https://open.feishu.cn/open-apis/im/v1/files`
- **文档**: https://open.feishu.cn/document/server-docs/im-v1/file/upload

### 请求参数

```
Content-Type: multipart/form-data

参数:
- file: 文件（必填）
- file_type: 文件类型（可选）
```

### 响应示例

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "file_key": "fc_v3_xxxxx"
  }
}
```

### 限制

| 项目 | 限制 |
|------|------|
| 文件大小 | ≤ 100MB |
| 格式 | PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, ZIP 等 |

---

## 发送消息 API

### 基本信息

- **端点**: `POST https://open.feishu.cn/open-apis/im/v1/messages`
- **文档**: https://open.feishu.cn/document/server-docs/im-v1/message/create

### 发送文本 + 图片消息

```json
{
  "receive_id": "ou_xxx",
  "content": "{\"text\":\"消息内容\",\"image_key\":\"img_v3_xxx\"}",
  "msg_type": "text"
}
```

### 发送文件消息

```json
{
  "receive_id": "ou_xxx",
  "content": "{\"file_key\":\"fc_v3_xxx\",\"file_name\":\"文档.pdf\"}",
  "msg_type": "file"
}
```

---

## 错误码

| 错误码 | 说明 | 解决方案 |
|--------|------|----------|
| 99992361 | open_id cross app | 使用正确的应用获取 open_id |
| 99991931 | 文件过大 | 压缩文件或分卷 |
| 99991932 | 文件格式不支持 | 转换为支持的格式 |
| 99991933 | 上传频率超限 | 降低上传频率 |

---

## 认证方式

### App Access Token

```bash
curl -X POST "https://open.feishu.cn/open-apis/auth/v3/app_access_token/internal" \
  -H "Content-Type: application/json" \
  -d '{
    "app_id": "cli_xxx",
    "app_secret": "xxx"
  }'
```

### User Access Token

用于需要用户授权的场景。

---

## 最佳实践

1. **使用官方 SDK**：优先使用飞书官方 SDK
2. **错误重试**：网络错误时实现指数退避重试
3. **文件验证**：上传前验证文件大小和格式
4. **临时文件清理**：上传后及时清理临时文件
5. **日志记录**：记录上传日志便于排查问题

---

## 相关链接

- [飞书开放平台](https://open.feishu.cn/)
- [API 文档中心](https://open.feishu.cn/document)
- [SDK 下载](https://open.feishu.cn/document/ukTMukTMukTM/uAjMw4CM1kTMw4CM0QTN)
- [开发者社区](https://open.feishu.cn/community)
