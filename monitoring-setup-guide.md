# 番茄钟应用 - 生产环境监控配置指南

## 监控概述
- **应用名称**: 网页版番茄钟 (静态站点)
- **部署平台**: GitHub Pages + Vercel (双平台)
- **监控目标**: 确保99.9%可用性，快速发现问题
- **监控层级**: 基础设施 → 应用 → 用户体验

## 监控架构

### 1. 基础设施监控
```
GitHub Pages Status ←→ Vercel Status
        ↓                    ↓
[健康检查监控] ←→ [性能监控] ←→ [错误监控]
        ↓                    ↓
[告警系统] ←→ [仪表板] ←→ [日志系统]
```

### 2. 监控工具栈
- **健康检查**: UptimeRobot, Pingdom
- **性能监控**: Google Analytics, Vercel Analytics
- **错误监控**: Sentry (前端错误)
- **日志监控**: 平台内置日志
- **仪表板**: Grafana, 自定义状态页

## 详细配置

### 1. 健康检查监控

#### UptimeRobot 配置 (免费版)
1. **创建账户**: uptimerobot.com
2. **添加监控器** (需要2个):
   
   **监控器 1 - GitHub Pages**
   - 监控类型: HTTP(s)
   - 友好名称: Pomodoro Timer - GitHub Pages
   - URL: https://YOUR_USERNAME.github.io/pomodoro-timer-static/health.html
   - 检查间隔: 5分钟
   - 超时时间: 30秒
   - 关键字: "status.*OK"
   
   **监控器 2 - Vercel**
   - 监控类型: HTTP(s)
   - 友好名称: Pomodoro Timer - Vercel
   - URL: https://pomodoro-timer-static.vercel.app/health.html
   - 检查间隔: 5分钟
   - 超时时间: 30秒
   - 关键字: "status.*OK"

3. **告警设置**
   - 通知渠道: 邮箱, 短信(付费), Slack(集成)
   - 告警条件: 连续2次检查失败
   - 恢复通知: 服务恢复时通知

#### 备用方案: Pingdom
- 免费试用30天
- 更详细的性能指标
- 全球检查点

### 2. 性能监控

#### Google Analytics 4 (GA4)
1. **创建属性**
   - 属性名称: Pomodoro Timer Web
   - 时区: 根据用户所在地设置
   - 货币: USD

2. **安装跟踪代码**
   在 `index.html` 的 `<head>` 中添加:
   ```html
   <!-- Google tag (gtag.js) -->
   <script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXXXXX"></script>
   <script>
     window.dataLayer = window.dataLayer || [];
     function gtag(){dataLayer.push(arguments);}
     gtag('js', new Date());
     gtag('config', 'G-XXXXXXXXXX');
   </script>
   ```

3. **关键指标监控**
   - 用户数, 会话数, 页面浏览量
   - 平均会话时长
   - 跳出率
   - 设备分类

#### Vercel Analytics (如果使用Vercel付费版)
- 自动集成
- 实时性能数据
- Web Vitals 监控

### 3. 错误监控

#### Sentry (免费版)
1. **创建项目**
   - 项目名称: pomodoro-timer-web
   - 平台: JavaScript

2. **安装SDK**
   ```bash
   npm install @sentry/browser
   ```

3. **配置初始化**
   在应用入口文件添加:
   ```javascript
   import * as Sentry from "@sentry/browser";
   
   Sentry.init({
     dsn: "https://xxxxxxxxxxxxxx.ingest.sentry.io/xxxxxxx",
     environment: "production",
     release: "pomodoro-timer@1.0.0",
     // 采样率: 100% in development, 10% in production
     tracesSampleRate: process.env.NODE_ENV === 'production' ? 0.1 : 1.0,
   });
   ```

4. **监控内容**
   - JavaScript 运行时错误
   - 未处理的 Promise 拒绝
   - 资源加载失败
   - 用户反馈

### 4. 自定义监控脚本

#### 健康检查增强脚本
```bash
#!/bin/bash
# enhanced-health-check.sh

SITES=(
  "https://YOUR_USERNAME.github.io/pomodoro-timer-static/health.html"
  "https://pomodoro-timer-static.vercel.app/health.html"
)

for site in "${SITES[@]}"; do
  echo "检查: $site"
  
  # 检查HTTP状态
  status_code=$(curl -s -o /dev/null -w "%{http_code}" "$site")
  
  # 检查响应时间
  response_time=$(curl -s -o /dev/null -w "%{time_total}" "$site")
  
  # 检查内容
  content=$(curl -s "$site")
  
  if [ "$status_code" = "200" ] && echo "$content" | grep -q "status.*OK"; then
    echo "✅ 正常 (状态码: $status_code, 响应时间: ${response_time}s)"
  else
    echo "❌ 异常 (状态码: $status_code)"
    # 发送告警
    send_alert "$site 健康检查失败"
  fi
done
```

#### 性能监控脚本
```bash
#!/bin/bash
# performance-monitor.sh

# 使用PageSpeed Insights API
API_KEY="YOUR_GOOGLE_API_KEY"
SITE="https://pomodoro-timer-static.vercel.app"

# 获取性能数据
curl -s "https://www.googleapis.com/pagespeedonline/v5/runPagespeed?url=${SITE}&key=${API_KEY}" | \
  jq '.lighthouseResult.categories.performance.score * 100'

# 检查核心Web Vitals
curl -s "https://www.googleapis.com/pagespeedonline/v5/runPagespeed?url=${SITE}&key=${API_KEY}&strategy=mobile" | \
  jq '.lighthouseResult.audits'
```

### 5. 仪表板配置

#### 状态页 (Status Page)
1. **GitHub Pages 状态**: https://www.githubstatus.com/
2. **Vercel 状态**: https://www.vercel-status.com/
3. **自定义状态页** (使用UptimeRobot):
   - 创建公开状态页
   - 添加所有监控器
   - 自定义样式和域名

#### Grafana 仪表板 (可选)
1. **数据源**
   - Prometheus (如果需要)
   - 直接使用监控API

2. **关键面板**
   - 可用性趋势图
   - 响应时间图表
   - 错误率监控
   - 用户访问统计

### 6. 告警策略

#### 告警级别
1. **P0 - 紧急** (立即响应)
   - 条件: 双平台同时不可用
   - 通知: 所有渠道 (电话/短信/邮件/Slack)
   - 响应时间: < 5分钟

2. **P1 - 重要** (快速响应)
   - 条件: 单平台不可用 > 10分钟
   - 通知: 邮件 + Slack
   - 响应时间: < 30分钟

3. **P2 - 警告** (计划处理)
   - 条件: 性能下降 > 50%
   - 通知: 邮件
   - 响应时间: < 4小时

4. **P3 - 信息** (监控观察)
   - 条件: 轻微波动
   - 通知: 仪表板显示
   - 响应时间: 下一个工作日

#### 告警路由
```
监控系统 → 告警管理器 → 通知渠道
    ↓           ↓           ↓
[条件检测] → [级别分类] → [渠道分发]
    ↓           ↓           ↓
[数据收集] → [抑制规则] → [人员通知]
```

### 7. 备份和恢复监控

#### 双平台一致性检查
```bash
#!/bin/bash
# platform-consistency-check.sh

# 比较两个平台的内容
diff_content() {
  local url1=$1
  local url2=$2
  local file=$3
  
  content1=$(curl -s "${url1}/${file}")
  content2=$(curl -s "${url2}/${file}")
  
  if [ "$content1" = "$content2" ]; then
    echo "✅ ${file}: 内容一致"
  else
    echo "❌ ${file}: 内容不一致"
    # 记录差异
    echo "差异:" >> consistency.log
    diff <(echo "$content1") <(echo "$content2") >> consistency.log
  fi
}

# 检查关键文件
FILES=("index.html" "health.html" "assets/index-DSMTAlJR.js")

for file in "${FILES[@]}"; do
  diff_content \
    "https://YOUR_USERNAME.github.io/pomodoro-timer-static" \
    "https://pomodoro-timer-static.vercel.app" \
    "$file"
done
```

#### 自动恢复脚本
```bash
#!/bin/bash
# auto-recovery.sh

# 检测到故障时自动切换到备份平台
PRIMARY_URL="https://pomodoro-timer-static.vercel.app"
BACKUP_URL="https://YOUR_USERNAME.github.io/pomodoro-timer-static"

check_health() {
  curl -s -o /dev/null -w "%{http_code}" "$1/health.html" | grep -q "200"
}

if ! check_health "$PRIMARY_URL"; then
  echo "主平台故障，切换到备份平台"
  
  # 发送告警
  send_alert "主平台故障，已切换到备份平台"
  
  # 更新DNS或负载均衡器配置
  # 这里需要根据实际基础设施调整
  
  # 记录切换事件
  echo "$(date): 切换到备份平台" >> recovery.log
fi
```

### 8. 监控维护

#### 日常检查清单
- [ ] 健康检查状态正常
- [ ] 错误率在可接受范围内
- [ ] 性能指标达标
- [ ] 告警系统正常工作
- [ ] 日志文件正常轮转

#### 每周审查
1. **性能趋势分析**
2. **错误模式识别**
3. **告警有效性评估**
4. **监控配置优化**

#### 每月报告
- 可用性统计 (目标: 99.9%)
- 性能基准对比
- 重大事件回顾
- 改进计划

### 9. 成本估算

#### 免费方案
- UptimeRobot: 50个监控器 (免费)
- Google Analytics: 完全免费
- Sentry: 5,000个事件/月 (免费)
- GitHub Pages: 完全免费
- Vercel: 100GB带宽/月 (免费)

#### 付费方案 (如果需要)
- Pingdom: $10-40/月
- Sentry Pro: $26/月起
- Vercel Pro: $20/月起
- 自定义域名: $10-15/年

### 10. 实施时间表

#### 立即实施 (第1天)
1. 配置UptimeRobot健康检查
2. 添加Google Analytics
3. 设置基础告警

#### 短期实施 (第1周)
1. 配置Sentry错误监控
2. 创建自定义监控脚本
3. 设置状态页

#### 长期优化 (第1月)
1. 性能基准测试
2. 监控仪表板优化
3. 自动化恢复机制

## 紧急联系人

### 技术支持
- **主要联系人**: [姓名] - [电话] - [邮箱]
- **备用联系人**: [姓名] - [电话] - [邮箱]
- **运维团队**: [团队联系方式]

### 服务提供商
- **GitHub支持**: https://support.github.com
- **Vercel支持**: https://vercel.com/support
- **域名注册商**: [提供商联系方式]

## 文档维护

### 版本历史
- **v1.0** (2026-03-10): 初始版本，基础监控配置
- **v1.1** (计划): 添加高级监控功能
- **v1.2** (计划): 集成自动化恢复

### 更新流程
1. 监控配置变更前评审
2. 变更后验证测试
3. 文档同步更新
4. 团队通知

---

**文档状态**: 就绪实施  
**最后更新**: 2026-03-10  
**负责人**: [部署团队]  

**重要提示**: 在实际部署前，请将所有占位符(如YOUR_USERNAME, YOUR_API_KEY等)替换为实际值。