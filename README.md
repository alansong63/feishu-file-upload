# Feishu File Upload

📤 飞书文件/图片上传工具

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 简介

解决「收到文件路径字符串而非实际文件」的问题，提供正确的飞书文件上传方法。

## 快速开始

### 发送图片

```bash
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "测试图片" \
  --media "/path/to/image.jpg"
```

### 发送文档

```bash
openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "请查收" \
  --media "/path/to/document.pdf" \
  --filename "文档.pdf"
```

## 支持的文件类型

### 图片
- JPEG, PNG, GIF, WEBP, TIFF, BMP, ICO
- 最大：10MB

### 文档
- PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, ZIP
- 最大：100MB

## 使用脚本

```bash
# 使用提供的上传脚本
./scripts/upload.sh <文件路径> [目标用户] [消息内容]

# 示例
./scripts/upload.sh report.pdf ou_xxx "请查收报告"
```

## 详细文档

查看 [SKILL.md](SKILL.md) 获取完整文档，包括：
- 触发条件
- 完整示例
- 错误处理
- 最佳实践
- API 参考

## 安装

```bash
# 克隆到 skills 目录
git clone https://github.com/alansong63/feishu-file-upload.git \
  ~/.openclaw/workspace/skills/feishu-file-upload
```

## 使用示例

### 示例 1: 发送截图

```bash
#!/bin/bash
SCREENSHOT="/tmp/screenshot.png"
import "$SCREENSHOT"

openclaw message send \
  --channel feishu \
  --account assistant \
  --target "ou_xxx" \
  --message "屏幕截图" \
  --media "$SCREENSHOT"
```

### 示例 2: 批量发送

```bash
for img in screenshots/*.png; do
    openclaw message send \
      --channel feishu \
      --account assistant \
      --target "ou_xxx" \
      --media "$img"
    sleep 1
done
```

## 常见问题

### Q: 为什么发送的是路径而不是文件？
A: 确保使用 `--media` 参数，而不是把路径放在 `--message` 中。

### Q: 文件上传失败？
A: 检查：
- 文件路径是否正确
- 文件大小是否超限
- 文件格式是否支持
- 是否有读取权限

### Q: 如何指定飞书账号？
A: 使用 `--account assistant` 参数（或其他配置的账号）。

## 版本控制

| 版本 | 日期 | 变更 |
|------|------|------|
| 1.0.0 | 2026-03-08 | 初始版本 |

## 更多信息

- [SKILL.md](SKILL.md) - 完整技能文档
- [scripts/upload.sh](scripts/upload.sh) - 上传脚本

---

**作者**: AlanSong  
**License**: MIT  
**GitHub**: https://github.com/alansong63/feishu-file-upload
