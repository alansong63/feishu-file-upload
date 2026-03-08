# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-03-08

### Added
- 初始版本发布
- 支持图片上传（JPEG, PNG, GIF, WEBP, TIFF, BMP, ICO）
- 支持文档上传（PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, ZIP）
- 提供 `upload.sh` 脚本工具
- 完整的 SKILL.md 文档
- 使用示例和最佳实践
- 错误处理和验证逻辑

### Features
- 文件大小检查（图片≤10MB，文档≤100MB）
- 文件格式验证
- 自动获取文件名
- 支持自定义目标和消息内容

---

## [Unreleased]

### Planned
- [ ] 支持批量上传
- [ ] 添加进度条显示
- [ ] 支持压缩图片
- [ ] 添加上传历史记录
