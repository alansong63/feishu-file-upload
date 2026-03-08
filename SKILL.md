---
name: feishu-file-upload
description: 飞书文件上传工具。提供正确的文件/图片上传方法，将本地路径转换为飞书消息。
version: 1.0.0
---

# Feishu File Upload

飞书文件/图片上传工具，解决「收到路径字符串而非实际文件」的问题。

## 触发条件

**会触发：**
- "怎么上传文件到飞书"
- "发送图片给 xxx"
- "把这份文档发到飞书"
- "上传 PDF/Excel/Word"
- 任何需要在飞书中发送文件的场景

**不会触发：**
- 其他平台的文件上传（Telegram/WhatsApp 等）
- 纯文本消息

---

## 核心问题

### 问题描述

当用户发送文件时，AI 可能收到的是文件路径字符串（如 `/home/ubuntu/.openclaw/media/inbound/xxx.jpg`），而不是实际的文件内容。这导致：

1. ❌ 直接把路径当作文本发送
2. ❌ 飞书无法识别路径，显示为普通文字
3. ❌ 用户看不到实际的文件/图片

### 正确做法

使用 `openclaw message send` 的 `--media` 参数，它会自动：
- ✅ 读取本地文件
- ✅ 上传到飞书服务器
- ✅ 返回 `image_key` 或 `file_key`
- ✅ 在消息中正确显示

---

## ⚠️ 重要限制

### 文件路径限制

OpenClaw 的 `--media` 参数对文件路径有安全限制，**只允许以下目录**：

- ✅ `/home/ubuntu/.openclaw/media/inbound/` -  inbound 消息目录
- ✅ `/home/ubuntu/.openclaw/workspace/` - 主 workspace 目录
- ✅ `/home/ubuntu/.openclaw/workspace-manager/` - manager workspace
- ✅ `/home/ubuntu/.openclaw/workspace-assistant/` - assistant workspace
- ✅ 其他 `.openclaw` 下的 workspace 目录

**❌ 不允许的路径示例：**
- `/home/ubuntu/.openclaw/workspace-clerk/reports/` - clerk workspace（需确认是否在白名单）
- `/tmp/xxx` - 临时目录
- `/home/other-user/xxx` - 其他用户目录

### 解决方案

**如果文件不在允许的目录，有两种方案：**

**方案 A：移动到允许的目录**
```bash
# 复制到 workspace 目录
cp /path/to/file.pdf /home/ubuntu/.openclaw/workspace/

# 然后用新路径上传
openclaw message send --media "/home/ubuntu/.openclaw/workspace/file.pdf"
```

**方案 B：使用 feishu_doc upload_file（推荐用于 PDF/文档）**
```bash
# 上传到飞书云文档
feishu_doc upload_file \
  --doc_token "文档 token" \
  --file_path "/path/to/file.pdf" \
  --filename "文件名.pdf"

# 然后发送文档链接
openclaw message send --message "文档链接：https://feishu.cn/docx/xxx"
```

---

## 使用方法

### 方法 1: 图片上传（推荐）

```bash
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "这是测试图片" \
  --media "/path/to/image.jpg"
```

**支持的图片格式：**
- JPEG / JPG
- PNG
- GIF
- WEBP
- TIFF
- BMP
- ICO

**文件大小限制：** ≤ 10MB

---

### 方法 2: 文档上传

```bash
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "请查收附件" \
  --media "/path/to/document.pdf" \
  --filename "报告.pdf"
```

**支持的文档格式：**
- PDF
- DOC / DOCX
- XLS / XLSX
- PPT / PPTX
- TXT
- ZIP

**文件大小限制：** ≤ 100MB

---

### 方法 3: 使用 buffer（base64，可选）

适用于需要预处理文件的场景：

```bash
# 1. 转换文件为 base64
BASE64=$(base64 -w0 /path/to/image.jpg)

# 2. 发送
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --buffer "data:image/jpeg;base64,$BASE64" \
  --filename "image.jpg"
```

---

## 完整示例

### 示例 1: 发送截图

```bash
#!/bin/bash
# 发送截图到飞书

SCREENSHOT="/tmp/screenshot_$(date +%Y%m%d_%H%M%S).png"

# 1. 截取屏幕
import "$SCREENSHOT"

# 2. 发送到飞书
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_98c54a3d8c4a45b9a4d6de76eabcf291" \
  --message "屏幕截图" \
  --media "$SCREENSHOT"

# 3. 清理临时文件
rm "$SCREENSHOT"
```

---

### 示例 2: 发送日报 PDF

```bash
#!/bin/bash
# 发送日报 PDF 到飞书群

REPORT_DATE=$(date +%Y-%m-%d)
PDF_PATH="/home/ubuntu/reports/daily_${REPORT_DATE}.pdf"

if [ -f "$PDF_PATH" ]; then
    openclaw message send \
      --channel feishu \
      --account assistant \
      --target "chat_xxx" \
      --message "📊 ${REPORT_DATE} 日报请查收" \
      --media "$PDF_PATH" \
      --filename "${REPORT_DATE}_日报.pdf"
else
    echo "错误：文件不存在 - $PDF_PATH"
    exit 1
fi
```

---

### 示例 3: 批量发送图片

```bash
#!/bin/bash
# 批量发送项目截图到飞书

PROJECT_DIR="/home/ubuntu/project/screenshots"
TARGET="ou_xxx"

for img in "$PROJECT_DIR"/*.png; do
    filename=$(basename "$img")
    openclaw message send \
      --channel feishu \
      --account assistant \
      --target "$TARGET" \
      --message "项目截图：$filename" \
      --media "$img"
    sleep 1  # 避免频率限制
done
```

---

## 脚本模板

### 通用上传脚本

文件位置：`scripts/upload.sh`

```bash
#!/bin/bash
# 飞书文件上传脚本
# 用法：./upload.sh <文件路径> [目标用户/群] [消息内容]

set -euo pipefail

# 配置
ACCOUNT="assistant"  # 飞书账号
CHANNEL="feishu"
DEFAULT_TARGET="ou_626cf674e08c3cda8d8f6ea6a40567d4"  # 搭搭 assistant 应用中的 open_id
OPENCLAW_BIN="/home/ubuntu/.npm-global/bin/openclaw"

# 参数
FILE_PATH="${1:-}"
TARGET="${2:-$DEFAULT_TARGET}"
MESSAGE="${3:-请查收文件}"

# 检查
if [ -z "$FILE_PATH" ]; then
    echo "错误：请提供文件路径"
    echo "用法：$0 <文件路径> [目标用户/群] [消息内容]"
    exit 1
fi

if [ ! -f "$FILE_PATH" ]; then
    echo "错误：文件不存在 - $FILE_PATH"
    exit 1
fi

# 获取文件名
FILENAME=$(basename "$FILE_PATH")

# 上传
echo "正在上传：$FILENAME"
"$OPENCLAW_BIN" message send \
  --channel "$CHANNEL" \
  --account "$ACCOUNT" \
  --target "$TARGET" \
  --message "$MESSAGE" \
  --media "$FILE_PATH" \
  --filename "$FILENAME"

if [ $? -eq 0 ]; then
    echo "✅ 上传成功"
else
    echo "❌ 上传失败"
    exit 1
fi
```

---

## 错误处理

### 常见错误

| 错误 | 原因 | 解决方案 |
|------|------|----------|
| `file not found` | 文件路径不存在 | 检查路径是否正确 |
| `file too large` | 超过大小限制 | 压缩文件或分卷 |
| `unsupported format` | 文件格式不支持 | 转换为支持的格式 |
| `permission denied` | 无文件读取权限 | `chmod +r` 文件 |
| `network error` | 网络问题 | 重试或检查网络 |

### 错误处理示例

```bash
#!/bin/bash
# 带错误处理的上传脚本

FILE_PATH="$1"
MAX_SIZE_MB=100

# 检查文件存在
if [ ! -f "$FILE_PATH" ]; then
    echo "❌ 文件不存在：$FILE_PATH"
    exit 1
fi

# 检查文件大小
FILE_SIZE_MB=$(du -m "$FILE_PATH" | cut -f1)
if [ "$FILE_SIZE_MB" -gt "$MAX_SIZE_MB" ]; then
    echo "❌ 文件过大：${FILE_SIZE_MB}MB > ${MAX_SIZE_MB}MB"
    exit 1
fi

# 检查文件类型
EXTENSION="${FILE_PATH##*.}"
case "$EXTENSION" in
    jpg|jpeg|png|gif|webp|pdf|doc|docx|xls|xlsx|ppt|pptx|txt|zip)
        echo "✅ 文件格式支持：$EXTENSION"
        ;;
    *)
        echo "❌ 不支持的文件格式：$EXTENSION"
        exit 1
        ;;
esac

# 上传
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "文件：$(basename "$FILE_PATH")" \
  --media "$FILE_PATH"
```

---

## 最佳实践

### 1. 使用绝对路径

```bash
# ❌ 不推荐：相对路径
--media "./file.pdf"

# ✅ 推荐：绝对路径
--media "/home/ubuntu/files/file.pdf"
```

### 2. 添加文件名参数

```bash
# 明确指定文件名，避免乱码
--media "/path/to/file.pdf" --filename "报告.pdf"
```

### 3. 处理临时文件

```bash
# 创建临时文件
TEMP_FILE=$(mktemp /tmp/upload_XXXXXX.pdf)

# 使用后立即清理
trap "rm -f $TEMP_FILE" EXIT
```

### 4. 批量上传加延迟

```bash
# 避免频率限制
for file in *.pdf; do
    openclaw message send --media "$file"
    sleep 1  # 间隔 1 秒
done
```

---

## API 参考

### 飞书图片上传 API

- **端点**: `POST /open-apis/im/v1/images`
- **文档**: https://open.feishu.cn/document/uAjLw4CM/ukTMukTMukTM/reference/im-v1/image/create
- **限制**: 
  - 大小：≤ 10MB
  - 格式：JPEG, PNG, WEBP, GIF, TIFF, BMP, ICO

### 飞书文件上传 API

- **端点**: `POST /open-apis/im/v1/files`
- **文档**: https://open.feishu.cn/document/server-docs/im-v1/file/upload
- **限制**:
  - 大小：≤ 100MB
  - 格式：PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, ZIP 等

---

## 与其他 Skill 集成

### 在 skill 中调用

```bash
# 在其他 skill 的脚本中
source /home/ubuntu/.openclaw/workspace/skills/feishu-file-upload/scripts/upload.sh

upload_file "/path/to/report.pdf" "ou_xxx" "请查收报告"
```

### 作为工具函数

```bash
# 添加到 ~/.bashrc
feishu_upload() {
    /home/ubuntu/.openclaw/workspace/skills/feishu-file-upload/scripts/upload.sh "$@"
}

# 使用
feishu_upload report.pdf
```

---

## 版本历史

| 版本 | 日期 | 变更 |
|------|------|------|
| 1.0.0 | 2026-03-08 | 初始版本 |

---

**作者**: AlanSong  
**License**: MIT  
**GitHub**: https://github.com/alansong63/feishu-file-upload
