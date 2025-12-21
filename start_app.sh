#!/bin/bash

# 91写作 - 启动脚本
# 端口: 7860

set -e

PORT=7860

echo "🚀 启动 91写作..."

# 检查 Node.js
if ! command -v node &> /dev/null; then
    echo "❌ 未安装 Node.js，请先安装 Node.js >= 16.0.0"
    exit 1
fi

# 检查并清理端口
echo "🔍 检查端口 $PORT..."
PID=$(lsof -ti:$PORT 2>/dev/null || true)

if [ ! -z "$PID" ]; then
    echo "⚠️  端口 $PORT 被进程 $PID 占用，正在终止..."

    # 优雅终止
    kill -15 $PID 2>/dev/null || true
    sleep 1

    # 检查是否还在运行
    if kill -0 $PID 2>/dev/null; then
        echo "🔨 强制终止进程 $PID..."
        kill -9 $PID 2>/dev/null || true
    fi

    echo "✅ 端口 $PORT 已释放"
    sleep 2
else
    echo "✅ 端口 $PORT 可用"
fi

# 检查依赖
if [ ! -d "node_modules" ]; then
    echo "📦 安装依赖..."
    npm install
fi

# 启动开发服务器
echo "🚀 启动服务器 (端口: $PORT)..."
npm run dev
