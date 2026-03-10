#!/bin/bash

# Vercel部署脚本
set -e

echo "🚀 开始Vercel部署..."

# 检查Vercel Token
if [ -z "$VERCEL_TOKEN" ]; then
    echo "❌ Vercel Token未设置"
    exit 1
fi

# 创建临时目录用于部署
TEMP_DIR=$(mktemp -d)
echo "📁 创建临时目录: $TEMP_DIR"

# 复制dist目录内容
cp -r dist/* "$TEMP_DIR/"
cp vercel.json "$TEMP_DIR/"

# 创建package.json（如果需要）
if [ ! -f "$TEMP_DIR/package.json" ]; then
    cat > "$TEMP_DIR/package.json" << EOF
{
  "name": "pomodoro-timer-static",
  "version": "1.0.0",
  "description": "Pomodoro Timer Static Site",
  "scripts": {
    "start": "serve ."
  }
}
EOF
fi

# 切换到临时目录
cd "$TEMP_DIR"

echo "📦 准备部署文件..."
ls -la

# 使用Vercel CLI部署（如果可用）
if command -v vercel &> /dev/null; then
    echo "🔧 使用Vercel CLI部署..."
    VERCEL_TOKEN="$VERCEL_TOKEN" vercel --prod --token "$VERCEL_TOKEN" --yes
else
    echo "⚠️  Vercel CLI未安装，使用API部署..."
    # 这里可以添加API部署逻辑
    echo "📤 请手动部署到: https://vercel.com/new"
    echo "   使用GitHub仓库: https://github.com/LTCDing/pomodoro-timer-static"
fi

# 清理
cd -
rm -rf "$TEMP_DIR"

echo "✅ Vercel部署脚本执行完成"