# 高效时间管理工具箱 🕐✅📊

<div align="center">

**基于 HarmonyOS (鸿蒙) 的时间管理应用**

[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-API%2015-blue)](https://developer.harmonyos.com/)
[![ArkTS](https://img.shields.io/badge/ArkTS-5.0.3.135-green)](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-get-started-0000001504769321-V3)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

*专注管理时间 · 高效完成任务 · 数据驱动分析*

</div>

---

## 📖 项目简介

这是一个功能完整的时间管理应用,包含:

- 🕐 **计时工具**: 秒表 + 倒计时器,支持计次和预设
- ✅ **任务管理**: 创建专注任务,一键启动倒计时
- 📊 **数据分析**: 回顾历史记录,可视化效率指标

### 核心亮点

✨ **智能联动** - P2任务板与P1计时器无缝衔接  
⚡ **极简设计** - 大字体、大按钮,操作直观  
📈 **效率可视化** - 三色进度条反映时间掌控能力  
🎯 **专注体验** - 番茄工作法理念融入设计

---

## 🚀 快速开始

### 环境要求

- DevEco Studio 5.0.3.135 或更高版本
- HarmonyOS SDK API 15
- 目标设备: HarmonyOS 5.0+

### 运行步骤

```bash
1. 使用 DevEco Studio 打开项目目录
2. 等待依赖加载完成
3. 连接 HarmonyOS 设备或启动模拟器
4. 点击运行按钮 (Shift+F10)
5. 开始使用! 🎉
```

---

## 📱 功能预览

### P1: 计时工具
- ⏱️ 秒表模式:精确到毫秒,支持计次
- ⏰ 倒计时模式:自定义设置,快速预设(5/10/25/45分钟)
- 🔄 模式切换:一键在秒表和倒计时间切换

### P2: 专注任务
- ➕ 添加任务:设置任务名称和预估时长
- 🎯 开始专注:点击按钮自动跳转到计时器并设置时间
- 🗑️ 管理任务:快速删除不需要的任务

### P3: 回顾分析
- 📊 统计摘要:总时长、任务数、平均时长、效率指数
- 📈 历史记录:预估vs实际时间对比,效率进度条
- 🔍 数据筛选:全部/本周/本月三种视图

---

## 📂 项目结构

```
CourseProject/
├── entry/src/main/ets/pages/
│   └── Index.ets              # 主应用代码 (~1100行)
│
├── 📚 文档/
│   ├── README.md             # 本文档(项目入口)
│   ├── README_APP.md         # 详细功能说明
│   ├── USAGE_GUIDE.md        # 用户使用指南
│   ├── DEVELOPER_GUIDE.md    # 开发者文档
│   └── PROJECT_SUMMARY.md    # 项目交付总结
│
└── 配置文件/
    ├── build-profile.json5
    ├── hvigorfile.ts
    └── oh-package.json5
```

---

## 📚 文档导航

| 文档 | 内容 | 适合人群 |
|------|------|----------|
| [README_APP.md](./README_APP.md) | 应用功能、技术架构、设计理念 | 所有人 |
| [USAGE_GUIDE.md](./USAGE_GUIDE.md) | 详细使用指南、操作步骤、最佳实践 | 用户 |
| [DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md) | 代码架构、实现细节、扩展指南 | 开发者 |
| [PROJECT_SUMMARY.md](./PROJECT_SUMMARY.md) | 项目总结、交付清单、技术亮点 | 管理者 |

---

## 🎯 核心功能展示

### 智能联动工作流

```
P2: 创建任务"完成报告" (预估25分钟)
        ↓
点击"开始专注"按钮
        ↓
自动切换到 P1 计时器页面
        ↓
倒计时自动设置为 25:00
        ↓
点击"开始"进入专注状态
        ↓
倒计时结束或点击"取消"
        ↓
任务自动记录实际用时
        ↓
P3: 查看完成记录和效率分析
```

### 效率分析系统

| 颜色 | 效率范围 | 含义 |
|------|---------|------|
| 🟢 绿色 | 90% - 110% | 高效完成,时间掌控准确 |
| 🟠 橙色 | < 90% | 超时完成,需要优化规划 |
| 🔵 蓝色 | > 110% | 提前完成,预估可更紧凑 |

---

## 🛠️ 技术栈

- **开发语言**: ArkTS (TypeScript for HarmonyOS)
- **UI框架**: ArkUI 声明式开发范式
- **状态管理**: @State/@Provide/@Consume
- **组件**: Tabs, List, Grid, Progress, Dialog
- **图标**: SymbolGlyph (系统图标库)

---

## ✨ 核心技术亮点

### 1. 精确计时控制
```typescript
// 使用 Date.now() 保证秒表精度
const startTime = Date.now() - this.stopwatchTime;
setInterval(() => {
  this.stopwatchTime = Date.now() - startTime;
}, 10);
```

### 2. 跨页面通信
```typescript
// 使用 @Provide/@Consume 实现
@Provide('switchToTimer') switchToTimerFunc: (task: TaskItem) => void
@Consume('switchToTimer') switchToTimerFunc: (task: TaskItem) => void
```

### 3. 全局状态管理
```typescript
// 静态类管理应用数据
export class AppState {
  static tasks: TaskItem[] = [];
  static completedTasks: TaskItem[] = [];
  static currentTask: TaskItem | null = null;
}
```

---

## 📊 项目指标

| 指标 | 数值 |
|------|------|
| 代码行数 | ~1100行 (主应用) |
| 文档行数 | ~1200行 |
| 组件数量 | 4个 |
| 功能完成度 | 100% (核心功能) |
| 编译错误 | 0 |

---

## 🎓 适用场景

### 学生
- 📚 学习任务管理
- 📝 作业完成跟踪
- 🎯 自律习惯养成

### 职场
- 💼 工作任务专注
- 🍅 番茄工作法
- 📊 效率数据分析

### 运动
- 🏃 跑步计时
- 🏋️ 健身计时
- ⏱️ 运动数据记录

---

## 🚧 待实现功能

- [ ] 数据持久化 (Preferences)
- [ ] 完成提示音/振动
- [ ] 任务编辑功能
- [ ] 暗色主题
- [ ] 统计图表增强
- [ ] 数据导出功能

---

## 🤝 参与贡献

欢迎提交 Issue 和 Pull Request!

1. Fork 本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

---

## 📄 开源协议

本项目采用 [MIT](https://opensource.org/licenses/MIT) 协议开源。

---

## 🙏 致谢

- 感谢 HarmonyOS 团队提供优秀的开发平台
- 感谢所有贡献者和使用者的支持

---

## 📞 联系方式

- 📧 Email: [项目邮箱]
- 🐛 Issues: [GitHub Issues]
- 📖 文档: 查看本项目的 docs 目录

---

<div align="center">

**⭐ 如果这个项目对你有帮助,请给一个 Star! ⭐**

Made with ❤️ for HarmonyOS

*最后更新: 2025年11月11日*

</div>
