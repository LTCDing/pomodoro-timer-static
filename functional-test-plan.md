# 番茄钟应用 - 功能验证测试计划

## 测试概述
- **应用名称**: 网页版番茄钟
- **测试类型**: 功能验证测试 (FVT)
- **测试用例**: 53个
- **测试环境**: 生产环境 (GitHub Pages + Vercel)
- **测试目标**: 验证双平台部署的功能一致性

## 测试用例分类

### 1. 核心功能测试 (15个用例)
1. **计时器启动/停止**
   - 启动25分钟番茄钟
   - 暂停计时器
   - 恢复计时器
   - 停止计时器
   - 重置计时器

2. **时间周期管理**
   - 25分钟工作周期
   - 5分钟短休息
   - 15分钟长休息
   - 周期自动切换
   - 周期计数

3. **通知系统**
   - 工作结束通知
   - 休息结束通知
   - 浏览器通知权限
   - 声音提示
   - 视觉提示

### 2. 用户界面测试 (12个用例)
1. **响应式设计**
   - 桌面端布局 (≥1024px)
   - 平板端布局 (768px-1023px)
   - 移动端布局 (<768px)
   - 横屏/竖屏适配

2. **交互元素**
   - 按钮点击效果
   - 进度条动画
   - 时间显示更新
   - 状态指示器
   - 设置面板

3. **可访问性**
   - 键盘导航
   - 屏幕阅读器支持
   - 颜色对比度
   - 字体大小调整

### 3. 数据持久化测试 (8个用例)
1. **本地存储**
   - 保存设置
   - 保存统计
   - 保存任务列表
   - 恢复数据

2. **会话管理**
   - 页面刷新保持状态
   - 浏览器关闭恢复
   - 多标签页同步
   - 数据清理

### 4. 性能测试 (10个用例)
1. **加载性能**
   - 首次加载时间 (<3秒)
   - 缓存加载时间 (<1秒)
   - 资源文件大小
   - 代码分割效果

2. **运行时性能**
   - 计时器精度 (±1秒/小时)
   - 内存使用 (<100MB)
   - CPU使用率 (<5%)
   - 动画流畅度 (60fps)

3. **网络性能**
   - 离线功能
   - 弱网环境
   - CDN缓存
   - 资源预加载

### 5. 兼容性测试 (8个用例)
1. **浏览器兼容**
   - Chrome (最新版)
   - Firefox (最新版)
   - Safari (最新版)
   - Edge (最新版)

2. **操作系统兼容**
   - Windows 10/11
   - macOS
   - Linux
   - iOS/Android

## 测试执行计划

### 第一阶段：自动化测试 (30分钟)
```bash
# 1. 安装测试依赖
npm install --save-dev jest puppeteer

# 2. 运行核心功能测试
npm test -- --testPathPattern="core"

# 3. 运行UI测试
npm test -- --testPathPattern="ui"

# 4. 运行性能测试
npm test -- --testPathPattern="performance"
```

### 第二阶段：手动测试 (15分钟)
1. **跨平台测试**
   - 在不同设备上访问应用
   - 测试触摸交互
   - 验证通知功能

2. **用户体验测试**
   - 流程完整性
   - 错误处理
   - 帮助文档

3. **生产环境验证**
   - SSL证书验证
   - 域名解析
   - CDN缓存

### 第三阶段：监控验证 (15分钟)
1. **健康检查**
   ```bash
   curl -I https://pomodoro-timer.vercel.app/health.html
   curl -I https://username.github.io/pomodoro-timer/health.html
   ```

2. **性能监控**
   - Google PageSpeed Insights
   - Web Vitals 监控
   - 真实用户监控 (RUM)

3. **错误监控**
   - JavaScript 错误跟踪
   - 资源加载错误
   - API 错误 (如果有)

## 测试报告模板

### 测试执行摘要
- **测试开始时间**: [日期时间]
- **测试结束时间**: [日期时间]
- **测试执行者**: [姓名]
- **测试环境**: [环境描述]

### 测试结果统计
| 测试类别 | 用例总数 | 通过数 | 失败数 | 通过率 |
|---------|---------|--------|--------|--------|
| 核心功能 | 15 | [数字] | [数字] | [百分比] |
| 用户界面 | 12 | [数字] | [数字] | [百分比] |
| 数据持久化 | 8 | [数字] | [数字] | [百分比] |
| 性能测试 | 10 | [数字] | [数字] | [百分比] |
| 兼容性测试 | 8 | [数字] | [数字] | [百分比] |
| **总计** | **53** | **[数字]** | **[数字]** | **[百分比]** |

### 关键问题汇总
1. **严重问题** (阻止发布)
   - [问题描述]
   - [影响范围]
   - [解决方案]

2. **重要问题** (建议修复)
   - [问题描述]
   - [影响范围]
   - [建议方案]

3. **轻微问题** (可后续优化)
   - [问题描述]
   - [影响范围]
   - [优化建议]

### 平台对比结果
| 测试项目 | GitHub Pages | Vercel | 结果 |
|---------|-------------|--------|------|
| 首页加载时间 | [时间] | [时间] | [一致/差异] |
| 功能完整性 | [结果] | [结果] | [一致/差异] |
| 错误率 | [百分比] | [百分比] | [一致/差异] |
| 可用性 | [评分] | [评分] | [一致/差异] |

### 部署建议
1. **立即发布**: [是/否]
2. **需要修复**: [问题列表]
3. **监控重点**: [监控项]
4. **回滚计划**: [计划描述]

### 签字确认
- **测试负责人**: ____________________
- **开发负责人**: ____________________
- **产品负责人**: ____________________
- **运维负责人**: ____________________

## 自动化测试脚本示例

```javascript
// test/core-functionality.test.js
const puppeteer = require('puppeteer');

describe('番茄钟核心功能测试', () => {
  let browser;
  let page;

  beforeAll(async () => {
    browser = await puppeteer.launch();
    page = await browser.newPage();
    await page.goto('http://localhost:3000');
  });

  afterAll(async () => {
    await browser.close();
  });

  test('应该正确启动25分钟番茄钟', async () => {
    const startButton = await page.$('[data-testid="start-button"]');
    await startButton.click();
    
    // 验证计时器开始运行
    await page.waitForSelector('[data-testid="timer-running"]');
    const timerText = await page.$eval('[data-testid="timer-display"]', el => el.textContent);
    expect(timerText).toMatch(/^25:00/);
  });

  test('应该正确暂停和恢复计时器', async () => {
    const pauseButton = await page.$('[data-testid="pause-button"]');
    await pauseButton.click();
    
    // 验证计时器暂停
    await page.waitForSelector('[data-testid="timer-paused"]');
    
    const resumeButton = await page.$('[data-testid="resume-button"]');
    await resumeButton.click();
    
    // 验证计时器恢复
    await page.waitForSelector('[data-testid="timer-running"]');
  });

  // 更多测试用例...
});
```

## 紧急测试策略

由于时间限制，采用以下优先级测试：

1. **P0 - 必须测试** (立即执行)
   - 计时器基本功能
   - 页面可访问性
   - 跨平台一致性

2. **P1 - 应该测试** (有时间则执行)
   - 完整用户流程
   - 性能基准
   - 错误处理

3. **P2 - 可以测试** (后续补充)
   - 边缘情况
   - 压力测试
   - 长期稳定性

## 测试资源
- **测试数据**: 预定义的任务和设置
- **测试工具**: Jest, Puppeteer, Lighthouse
- **测试环境**: 本地开发环境 + 生产环境
- **文档**: 测试用例文档、测试报告模板

---

**最后更新**: 2026-03-10  
**版本**: 1.0  
**状态**: 就绪执行