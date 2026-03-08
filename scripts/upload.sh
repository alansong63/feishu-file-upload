#!/bin/bash
# 飞书文件上传脚本
# 用法：./upload.sh <文件路径> [目标用户/群] [消息内容]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"

# 配置
ACCOUNT="assistant"  # 飞书账号
CHANNEL="feishu"
DEFAULT_TARGET="ou_626cf674e08c3cda8d8f6ea6a40567d4"  # 搭搭 assistant 应用中的 open_id
OPENCLAW_BIN="/home/ubuntu/.npm-global/bin/openclaw"
MAX_SIZE_MB=100

# 支持的文件扩展名
SUPPORTED_EXTENSIONS=(
    # 图片
    "jpg" "jpeg" "png" "gif" "webp" "tiff" "bmp" "ico"
    # 文档
    "pdf" "doc" "docx" "xls" "xlsx" "ppt" "pptx" "txt" "zip"
)

# 参数
FILE_PATH="${1:-}"
TARGET="${2:-$DEFAULT_TARGET}"
MESSAGE="${3:-请查收文件}"

# 显示用法
usage() {
    echo "飞书文件上传脚本"
    echo ""
    echo "用法：$0 <文件路径> [目标用户/群] [消息内容]"
    echo ""
    echo "参数:"
    echo "  文件路径      要上传的文件路径（必需）"
    echo "  目标用户/群   飞书用户 ID 或群聊 ID（可选，默认：$DEFAULT_TARGET）"
    echo "  消息内容      附加的消息文本（可选，默认：请查收文件）"
    echo ""
    echo "示例:"
    echo "  $0 /path/to/report.pdf"
    echo "  $0 /path/to/image.jpg ou_xxx \"测试图片\""
    echo "  $0 /path/to/doc.pdf chat_xxx \"请查收文档\""
    echo ""
}

# 检查文件是否存在
check_file_exists() {
    if [ ! -f "$FILE_PATH" ]; then
        echo "❌ 错误：文件不存在 - $FILE_PATH"
        exit 1
    fi
}

# 检查文件大小
check_file_size() {
    local file_size_mb
    file_size_mb=$(du -m "$FILE_PATH" | cut -f1)
    
    if [ "$file_size_mb" -gt "$MAX_SIZE_MB" ]; then
        echo "❌ 错误：文件过大 - ${file_size_mb}MB > ${MAX_SIZE_MB}MB"
        exit 1
    fi
    
    echo "✅ 文件大小：${file_size_mb}MB"
}

# 检查文件扩展名
check_file_extension() {
    local extension="${FILE_PATH##*.}"
    extension=$(echo "$extension" | tr '[:upper:]' '[:lower:]')
    
    for supported in "${SUPPORTED_EXTENSIONS[@]}"; do
        if [ "$extension" = "$supported" ]; then
            echo "✅ 文件格式支持：$extension"
            return 0
        fi
    done
    
    echo "❌ 错误：不支持的文件格式 - $extension"
    echo "支持的格式：${SUPPORTED_EXTENSIONS[*]}"
    exit 1
}

# 上传文件
upload_file() {
    local filename
    filename=$(basename "$FILE_PATH")
    
    echo "📤 正在上传：$filename"
    echo "📍 目标：$TARGET"
    echo "💬 消息：$MESSAGE"
    echo ""
    
    # 执行上传
    # 注意：openclaw message send 不支持 --filename 参数，文件名会自动从路径提取
    "$OPENCLAW_BIN" message send \
        --channel "$CHANNEL" \
        --account "$ACCOUNT" \
        --target "$TARGET" \
        --message "$MESSAGE" \
        --media "$FILE_PATH"
    
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        echo ""
        echo "✅ 上传成功！"
    else
        echo ""
        echo "❌ 上传失败，退出码：$exit_code"
        exit $exit_code
    fi
}

# 主函数
main() {
    # 检查参数
    if [ -z "$FILE_PATH" ] || [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        usage
        exit 0
    fi
    
    echo "━━━━━━━━━━━━━━━━━━━━"
    echo "🦞 飞书文件上传"
    echo "━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    # 执行检查
    check_file_exists
    check_file_size
    check_file_extension
    
    echo ""
    
    # 上传文件
    upload_file
}

# 运行主函数
main "$@"
