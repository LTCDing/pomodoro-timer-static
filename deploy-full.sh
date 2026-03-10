#!/bin/bash

# 🚀 完整双平台部署脚本
# 包含GitHub Pages和Vercel部署

set -e

echo "========================================="
echo "🍅 番茄钟应用 - 完整生产部署脚本"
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

# 检查环境变量
check_env_vars() {
    log_info "检查环境变量..."
    
    if [ -z "$GITHUB_TOKEN" ]; then
        log_error "GITHUB_TOKEN未设置"
        return 1
    else
        log_success "GITHUB_TOKEN已设置"
    fi
    
    if [ -z "$VERCEL_TOKEN" ]; then
        log_error "VERCEL_TOKEN未设置"
        return 1
    else
        log_success "VERCEL_TOKEN已设置"
    fi
    
    return 0
}

# 检查必要文件
check_required_files() {
    log_info "检查必要文件..."
    
    local missing_files=()
    
    # 检查dist目录下的必要文件
    for file in favicon.ico manifest.json robots.txt sitemap.xml; do
        if [ ! -f "dist/$file" ]; then
            missing_files+=("$file")
        fi
    done
    
    if [ ${#missing_files[@]} -eq 0 ]; then
        log_success "所有必要文件都存在"
        return 0
    else
        log_error "缺少文件: ${missing_files[*]}"
        return 1
    fi
}

# 初始化Git仓库
init_git_repo() {
    log_info "初始化Git仓库..."
    
    if [ -d ".git" ]; then
        log_success "Git仓库已存在"
        return 0
    fi
    
    git init
    git add .
    git commit -m "Initial commit: Pomodoro Timer v1.0"
    
    log_success "Git仓库初始化完成"
    return 0
}

# 配置GitHub远程仓库
setup_github_remote() {
    local repo_name="pomodoro-timer-static"
    local username="LTCDing"
    
    log_info "配置GitHub远程仓库..."
    
    # 检查是否已配置远程仓库
    if git remote | grep -q origin; then
        log_success "远程仓库已配置"
        return 0
    fi
    
    # 使用Token配置远程仓库
    git remote add origin "https://${GITHUB_TOKEN}@github.com/${username}/${repo_name}.git"
    
    log_success "GitHub远程仓库配置完成"
    return 0
}

# 部署到GitHub Pages
deploy_github_pages() {
    log_info "开始GitHub Pages部署..."
    
    # 推送代码到GitHub
    git branch -M main
    git push -u origin main
    
    log_success "代码已推送到GitHub"
    
    # 启用GitHub Pages
    log_info "启用GitHub Pages..."
    
    local response
    response=$(curl -s -X POST \
        -H "Authorization: token $GITHUB_TOKEN" \
        -H "Accept: application/vnd.github.v3+json" \
        https://api.github.com/repos/LTCDing/pomodoro-timer-static/pages \
        -d '{"source":{"branch":"main","path":"/"}}')
    
    if echo "$response" | grep -q "html_url"; then
        local pages_url
        pages_url=$(echo "$response" | grep -o '"html_url":"[^"]*"' | cut -d'"' -f4)
        log_success "GitHub Pages已启用: $pages_url"
        return 0
    else
        log_error "启用GitHub Pages失败"
        return 1
    fi
}

# 部署到Vercel
deploy_vercel() {
    log_info "开始Vercel部署..."
    
    # 检查Vercel CLI是否安装
    if ! command -v vercel &> /dev/null; then
        log_warning "Vercel CLI未安装，尝试安装..."
        npm install -g vercel@latest || {
            log_error "安装Vercel CLI失败"
            return 1
        }
    fi
    
    # 使用Vercel CLI部署
    VERCEL_TOKEN="$VERCEL_TOKEN" vercel --prod --token "$VERCEL_TOKEN" --yes
    
    if [ $? -eq 0 ]; then
        log_success "Vercel部署完成"
        return 0
    else
        log_error "Vercel部署失败"
        return 1
    fi
}

# 验证部署
verify_deployment() {
    log_info "验证部署..."
    
    local github_url="https://ltcding.github.io/pomodoro-timer-static/"
    local vercel_url="https://deploy-light-pi.vercel.app"
    
    log_info "验证GitHub Pages: $github_url"
    local github_status
    github_status=$(curl -s -o /dev/null -w "%{http_code}" "$github_url")
    
    if [ "$github_status" -eq 200 ]; then
        log_success "GitHub Pages可访问 (HTTP $github_status)"
    else
        log_warning "GitHub Pages返回HTTP $github_status (可能还在部署中)"
    fi
    
    log_info "验证Vercel: $vercel_url"
    local vercel_status
    vercel_status=$(curl -s -o /dev/null -w "%{http_code}" "$vercel_url")
    
    if [ "$vercel_status" -eq 200 ]; then
        log_success "Vercel可访问 (HTTP $vercel_status)"
    else
        log_error "Vercel不可访问 (HTTP $vercel_status)"
        return 1
    fi
    
    return 0
}

# 主函数
main() {
    echo ""
    log_info "开始完整部署流程..."
    
    # 步骤1: 检查环境变量
    if ! check_env_vars; then
        log_error "环境变量检查失败，退出"
        exit 1
    fi
    
    # 步骤2: 检查必要文件
    if ! check_required_files; then
        log_warning "缺少必要文件，继续部署..."
    fi
    
    # 步骤3: 初始化Git仓库
    if ! init_git_repo; then
        log_error "Git仓库初始化失败"
        exit 1
    fi
    
    # 步骤4: 配置GitHub远程仓库
    if ! setup_github_remote; then
        log_error "GitHub远程仓库配置失败"
        exit 1
    fi
    
    # 步骤5: 部署到GitHub Pages
    if ! deploy_github_pages; then
        log_warning "GitHub Pages部署遇到问题，继续Vercel部署..."
    fi
    
    # 步骤6: 部署到Vercel
    if ! deploy_vercel; then
        log_error "Vercel部署失败"
        exit 1
    fi
    
    # 步骤7: 验证部署
    if ! verify_deployment; then
        log_warning "部署验证遇到问题，请稍后检查"
    fi
    
    echo ""
    log_success "🎉 完整部署流程完成！"
    echo ""
    echo "📊 部署结果:"
    echo "  - GitHub Pages: https://ltcding.github.io/pomodoro-timer-static/"
    echo "  - Vercel: https://deploy-light-pi.vercel.app"
    echo "  - GitHub仓库: https://github.com/LTCDing/pomodoro-timer-static"
    echo ""
    echo "⏱️  开始时间: $(date -d @$(stat -c %Y /proc/$$) '+%Y-%m-%d %H:%M:%S')"
    echo "⏱️  结束时间: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "========================================="
}

# 执行主函数
main "$@"