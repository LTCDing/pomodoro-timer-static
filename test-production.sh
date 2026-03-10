#!/bin/bash

# 🚀 生产环境功能验证测试

set -e

echo "========================================="
echo "🍅 番茄钟应用 - 生产环境验证测试"
echo "========================================="
echo "开始时间: $(date)"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 测试URLs
VERCEL_URL="https://deploy-light-pi.vercel.app"
GITHUB_PAGES_URL="https://ltcding.github.io/pomodoro-timer-static"

# 测试函数
test_url() {
    local url=$1
    local name=$2
    
    log_info "测试 $name: $url"
    
    # 检查HTTP状态码
    local status_code
    status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url")
    
    if [ "$status_code" -eq 200 ]; then
        log_success "$name 可访问 (HTTP $status_code)"
        return 0
    elif [ "$status_code" -eq 404 ]; then
        log_warning "$name 返回404 (可能还在部署中)"
        return 1
    else
        log_error "$name 不可访问 (HTTP $status_code)"
        return 2
    fi
}

test_health_check() {
    local url=$1
    local name=$2
    
    log_info "测试 $name 健康检查: $url/health.html"
    
    local status_code
    status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url/health.html")
    
    if [ "$status_code" -eq 200 ]; then
        log_success "$name 健康检查通过 (HTTP $status_code)"
        return 0
    else
        log_error "$name 健康检查失败 (HTTP $status_code)"
        return 1
    fi
}

test_resources() {
    local url=$1
    local name=$2
    
    log_info "测试 $name 资源文件..."
    
    # 测试主JS文件
    local js_status
    js_status=$(curl -s -o /dev/null -w "%{http_code}" "$url/assets/index-DSMTAlJR.js")
    
    if [ "$js_status" -eq 200 ]; then
        log_success "$name JavaScript资源可访问"
    else
        log_error "$name JavaScript资源不可访问 (HTTP $js_status)"
    fi
    
    # 测试CSS文件
    local css_status
    css_status=$(curl -s -o /dev/null -w "%{http_code}" "$url/assets/index-C1flycon.css")
    
    if [ "$css_status" -eq 200 ]; then
        log_success "$name CSS资源可访问"
    else
        log_error "$name CSS资源不可访问 (HTTP $css_status)"
    fi
}

# 主测试流程
echo ""
echo "🔍 开始生产环境验证..."
echo ""

# 测试Vercel
echo "=== Vercel部署验证 ==="
if test_url "$VERCEL_URL" "Vercel"; then
    test_health_check "$VERCEL_URL" "Vercel"
    test_resources "$VERCEL_URL" "Vercel"
fi

echo ""

# 测试GitHub Pages
echo "=== GitHub Pages部署验证 ==="
if test_url "$GITHUB_PAGES_URL" "GitHub Pages"; then
    test_health_check "$GITHUB_PAGES_URL" "GitHub Pages"
    test_resources "$GITHUB_PAGES_URL" "GitHub Pages"
else
    log_warning "GitHub Pages可能还在部署中，稍后重试"
fi

echo ""
echo "========================================="
echo "✅ 生产环境验证测试完成"
echo "结束时间: $(date)"
echo "========================================="