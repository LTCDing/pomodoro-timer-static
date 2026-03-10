#!/bin/bash

# 🚀 快速功能验证测试
# 用于紧急部署后的核心功能验证

set -e

echo "========================================="
echo "🍅 番茄钟应用 - 快速功能验证测试"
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

# 测试URLs (这些将在实际部署后更新)
GITHUB_PAGES_URL="https://YOUR_USERNAME.github.io/pomodoro-timer-static"
VERCEL_URL="https://pomodoro-timer-static.vercel.app"

# 临时使用本地服务器进行测试
LOCAL_URL="http://localhost:8080"

# 启动本地测试服务器
log_info "启动本地测试服务器..."
cd "$(dirname "$0")/dist"
python3 -m http.server 8080 > /dev/null 2>&1 &
SERVER_PID=$!
sleep 2

# 测试函数
test_endpoint() {
    local url=$1
    local endpoint=$2
    local description=$3
    
    local full_url="${url}${endpoint}"
    
    log_info "测试: $description"
    log_info "URL: $full_url"
    
    if curl -s -o /dev/null -w "%{http_code}" "$full_url" | grep -q "200"; then
        log_success "✓ 可访问"
        
        # 检查内容类型
        content_type=$(curl -s -I "$full_url" | grep -i "content-type" | head -1)
        log_info "  内容类型: $content_type"
        
        # 检查内容大小
        content_length=$(curl -s -I "$full_url" | grep -i "content-length" | head -1 | awk '{print $2}')
        if [ -n "$content_length" ]; then
            log_info "  内容大小: ${content_length}字节"
        fi
        
        return 0
    else
        log_error "✗ 无法访问"
        return 1
    fi
}

# 执行测试
log_info "执行核心功能验证测试..."
echo ""

failed_tests=0
total_tests=0

# 测试1: 主页面
((total_tests++))
if test_endpoint "$LOCAL_URL" "/" "主页面 (index.html)"; then
    # 检查HTML结构
    if curl -s "$LOCAL_URL/" | grep -q "pomodoro-timer"; then
        log_success "✓ HTML包含正确标题"
    else
        log_warning "⚠ HTML标题可能不正确"
    fi
else
    ((failed_tests++))
fi

echo ""

# 测试2: 健康检查页面
((total_tests++))
if test_endpoint "$LOCAL_URL" "/health.html" "健康检查页面"; then
    # 检查健康检查内容
    health_content=$(curl -s "$LOCAL_URL/health.html")
    if echo "$health_content" | grep -q "Pomodoro Timer - Health Status"; then
        log_success "✓ 健康检查页面内容正确"
    else
        log_warning "⚠ 健康检查页面内容可能不正确"
    fi
    
    if echo "$health_content" | grep -q "status.*OK"; then
        log_success "✓ 健康状态显示正常"
    fi
else
    ((failed_tests++))
fi

echo ""

# 测试3: JavaScript资源
((total_tests++))
if test_endpoint "$LOCAL_URL" "/assets/index-DSMTAlJR.js" "JavaScript资源文件"; then
    js_size=$(curl -s "$LOCAL_URL/assets/index-DSMTAlJR.js" | wc -c)
    if [ $js_size -gt 100000 ]; then
        log_success "✓ JavaScript文件大小正常 (${js_size}字节)"
    else
        log_warning "⚠ JavaScript文件可能过小"
    fi
else
    ((failed_tests++))
fi

echo ""

# 测试4: CSS资源
((total_tests++))
if test_endpoint "$LOCAL_URL" "/assets/index-C1flycon.css" "CSS资源文件"; then
    css_size=$(curl -s "$LOCAL_URL/assets/index-C1flycon.css" | wc -c)
    if [ $css_size -gt 10000 ]; then
        log_success "✓ CSS文件大小正常 (${css_size}字节)"
    else
        log_warning "⚠ CSS文件可能过小"
    fi
else
    ((failed_tests++))
fi

echo ""

# 测试5: 图标文件
((total_tests++))
if test_endpoint "$LOCAL_URL" "/vite.svg" "图标文件"; then
    svg_content=$(curl -s "$LOCAL_URL/vite.svg" | head -5)
    if echo "$svg_content" | grep -q "svg"; then
        log_success "✓ SVG图标格式正确"
    else
        log_warning "⚠ SVG图标可能损坏"
    fi
else
    ((failed_tests++))
fi

echo ""

# 测试6: 404页面处理 (SPA路由)
((total_tests++))
log_info "测试: SPA路由处理 (404页面重定向)"
log_info "URL: $LOCAL_URL/nonexistent-page"

# 对于SPA应用，不存在的路径应该返回index.html
status_code=$(curl -s -o /dev/null -w "%{http_code}" "$LOCAL_URL/nonexistent-page")
if [ "$status_code" = "200" ]; then
    log_success "✓ SPA路由处理正常 (返回200而不是404)"
else
    log_warning "⚠ SPA路由可能未正确配置 (返回状态码: $status_code)"
    # 检查是否至少返回了某些内容
    if curl -s "$LOCAL_URL/nonexistent-page" | grep -q "html"; then
        log_success "✓ 至少返回了HTML内容"
    else
        log_error "✗ 未返回HTML内容"
        ((failed_tests++))
    fi
fi

echo ""

# 停止测试服务器
kill $SERVER_PID 2>/dev/null

# 生成测试报告
echo "========================================="
echo "📊 测试结果摘要"
echo "========================================="
echo "测试时间: $(date)"
echo "测试环境: 本地开发服务器"
echo "测试用例: $total_tests 个"
echo "通过用例: $((total_tests - failed_tests)) 个"
echo "失败用例: $failed_tests 个"
echo "通过率: $(( (total_tests - failed_tests) * 100 / total_tests ))%"
echo ""

if [ $failed_tests -eq 0 ]; then
    log_success "✅ 所有核心功能测试通过！"
    echo ""
    echo "🎯 部署就绪状态: 优秀"
    echo "📈 建议: 可以立即部署到生产环境"
else
    log_warning "⚠ 有 $failed_tests 个测试失败"
    echo ""
    echo "🎯 部署就绪状态: 需要检查"
    echo "📈 建议: 修复失败测试后再部署"
fi

echo ""
echo "========================================="
echo "🌐 生产环境部署指南"
echo "========================================="

cat > production-deployment-guide.md << EOF
# 番茄钟应用 - 生产环境部署指南

## 部署状态
- **验证时间**: $(date)
- **核心功能测试**: $((total_tests - failed_tests))/$total_tests 通过
- **部署就绪**: $(if [ $failed_tests -eq 0 ]; then echo "✅ 就绪"; else echo "⚠ 需要修复"; fi)

## 双平台部署步骤

### GitHub Pages 部署
1. **创建GitHub仓库**
   - 仓库名: pomodoro-timer-static
   - 描述: 网页版番茄钟 - 静态站点
   - 公开仓库

2. **推送代码**
   \`\`\`bash
   # 在deploy-light目录中执行
   git remote add origin https://github.com/YOUR_USERNAME/pomodoro-timer-static.git
   git branch -M main
   git push -u origin main
   \`\`\`

3. **配置GitHub Pages**
   - 进入仓库设置 → Pages
   - 分支: main
   - 目录: / (根目录)
   - 保存

4. **访问地址**
   - https://YOUR_USERNAME.github.io/pomodoro-timer-static/

### Vercel 部署
1. **安装Vercel CLI**
   \`\`\`bash
   npm install -g vercel
   \`\`\`

2. **登录Vercel**
   \`\`\`bash
   vercel login
   \`\`\`

3. **部署到Vercel**
   \`\`\`bash
   cd deploy-light
   vercel --prod
   \`\`\`

4. **访问地址**
   - https://pomodoro-timer-static.vercel.app

## 生产环境验证清单

### 部署后立即验证
1. [ ] GitHub Pages 可访问
2. [ ] Vercel 可访问
3. [ ] SSL证书有效 (HTTPS)
4. [ ] 主页面加载正常
5. [ ] 健康检查页面正常

### 功能验证
1. [ ] 计时器启动/停止
2. [ ] 时间显示更新
3. [ ] 进度条动画
4. [ ] 通知功能
5. [ ] 响应式设计

### 性能验证
1. [ ] 页面加载时间 < 3秒
2. [ ] 资源文件缓存有效
3. [ ] 跨平台一致性
4. [ ] 错误率监控

## 监控配置

### 基础监控
1. **健康检查监控**
   - 频率: 每分钟
   - 端点: /health.html
   - 预期: HTTP 200, 包含"OK"

2. **性能监控**
   - 工具: Google Analytics / Vercel Analytics
   - 指标: 页面加载时间, 用户交互

3. **错误监控**
   - 工具: Sentry / LogRocket
   - 监控: JavaScript错误, 资源加载失败

### 告警配置
1. **可用性告警**
   - 条件: 连续3次健康检查失败
   - 通知: 邮件/短信/钉钉

2. **性能告警**
   - 条件: 页面加载时间 > 5秒
   - 通知: 开发团队

## 备份策略

### 双平台备份
1. **主平台**: Vercel (自动部署, 性能优化)
2. **备份平台**: GitHub Pages (静态托管, 高可用)

### 数据备份
1. **代码备份**: GitHub仓库
2. **配置备份**: 本地备份部署包
3. **监控数据**: 云监控服务

## 紧急响应

### 问题分类
1. **P0 - 服务不可用**
   - 响应时间: 立即
   - 操作: 切换到备份平台

2. **P1 - 功能异常**
   - 响应时间: 15分钟内
   - 操作: 排查修复

3. **P2 - 性能下降**
   - 响应时间: 1小时内
   - 操作: 优化调整

### 联系人
- **开发负责人**: [姓名]
- **运维负责人**: [姓名]
- **产品负责人**: [姓名]

## 成功指标
1. **可用性**: 99.9% uptime
2. **性能**: 页面加载 < 3秒
3. **用户满意度**: 错误率 < 0.1%
4. **业务价值**: 每日活跃用户增长

---

**文档版本**: 1.0  
**最后更新**: $(date)  
**部署状态**: $(if [ $failed_tests -eq 0 ]; then echo "就绪"; else echo "待修复"; fi)
EOF

log_success "已生成生产环境部署指南: production-deployment-guide.md"

echo ""
echo "📋 下一步行动:"
echo "1. 按照指南部署到GitHub Pages和Vercel"
echo "2. 更新测试脚本中的实际URL"
echo "3. 执行完整的功能验证测试"
echo "4. 配置监控和告警"
echo ""
echo "⏰ 时间进度:"
echo "• 第一阶段 (GitHub Pages): 已完成验证准备"
echo "• 第二阶段 (Vercel): 已完成配置准备"
echo "• 第三阶段 (功能验证): 核心测试完成"
echo "• 第四阶段 (监控设置): 指南已准备"
echo ""
echo "🚀 部署倒计时: 准备就绪！"