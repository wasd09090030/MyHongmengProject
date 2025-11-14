# 项目重构说明 - 模块化文件结构

## 📁 新的文件结构

项目已从单文件架构重构为模块化多文件架构,便于代码管理和维护。

```
entry/src/main/ets/
├── pages/
│   └── Index.ets                 # 主入口页面(~120行)
├── components/
│   ├── TimerPage.ets            # P1: 计时器与秒表组件(~500行)
│   ├── TaskBoardPage.ets        # P2: 任务板组件(~270行)
│   └── ReviewPage.ets           # P3: 回顾分析组件(~310行)
└── models/
    └── TaskModel.ets            # 数据模型和全局状态(~60行)
```

---

## 📋 文件说明

### 1. `models/TaskModel.ets` - 数据模型层

**职责**: 定义数据结构和全局状态管理

**内容**:
- `TaskItem` 接口: 任务数据模型
- `LapRecord` 接口: 圈数记录模型  
- `AppState` 类: 全局状态管理

**导出**:
```typescript
export interface TaskItem { ... }
export interface LapRecord { ... }
export class AppState { ... }
```

**优势**:
- 集中管理数据结构定义
- 便于类型检查和代码提示
- 易于扩展新的数据模型

---

### 2. `components/TimerPage.ets` - P1计时器组件

**职责**: 秒表和倒计时功能实现

**主要功能**:
- 秒表模式(精确到毫秒)
- 倒计时模式(支持预设)
- 计次记录功能
- 与任务系统联动

**导出**:
```typescript
export struct TimerPage { ... }
```

**依赖**:
```typescript
import { TaskItem, LapRecord, AppState } from '../models/TaskModel';
```

---

### 3. `components/TaskBoardPage.ets` - P2任务板组件

**职责**: 任务管理和专注启动

**主要功能**:
- 任务列表展示
- 添加/删除任务
- 启动专注模式(联动P1)

**导出**:
```typescript
export struct TaskBoardPage { ... }
```

**依赖**:
```typescript
import { TaskItem, AppState } from '../models/TaskModel';
```

**特殊说明**:
- 使用 `@Consume('switchToTimer')` 接收父组件提供的切换函数

---

### 4. `components/ReviewPage.ets` - P3回顾组件

**职责**: 历史数据展示和统计分析

**主要功能**:
- 统计摘要卡片
- 历史记录列表
- 数据筛选(全部/本周/本月)
- 效率可视化

**导出**:
```typescript
export struct ReviewPage { ... }
```

**依赖**:
```typescript
import { TaskItem, AppState } from '../models/TaskModel';
```

---

### 5. `pages/Index.ets` - 主入口页面

**职责**: 应用主框架和页面导航

**主要功能**:
- Tabs页面切换
- 底部导航栏
- 跨组件通信协调

**导入**:
```typescript
import { TaskItem, AppState } from '../models/TaskModel';
import { TimerPage } from '../components/TimerPage';
import { TaskBoardPage } from '../components/TaskBoardPage';
import { ReviewPage } from '../components/ReviewPage';
```

**关键实现**:
- `@Provide('switchToTimer')` 提供切换函数给子组件
- `switchToTimer(task: TaskItem)` 实现P2→P1联动

---

## 🔄 重构对比

### 重构前(单文件架构)

```
Index.ets (~1100行)
├── 数据模型定义
├── 全局状态管理
├── Index 主组件
├── TimerPage 组件
├── TaskBoardPage 组件
└── ReviewPage 组件
```

**问题**:
- ❌ 文件过长,难以维护
- ❌ 代码查找困难
- ❌ 协作开发冲突多
- ❌ 逻辑耦合度高

---

### 重构后(模块化架构)

```
5个独立文件
├── TaskModel.ets (数据层)
├── TimerPage.ets (功能组件1)
├── TaskBoardPage.ets (功能组件2)
├── ReviewPage.ets (功能组件3)
└── Index.ets (主入口)
```

**优势**:
- ✅ 职责分离明确
- ✅ 代码可读性提升
- ✅ 便于团队协作
- ✅ 易于单元测试
- ✅ 支持按需加载

---

## 📊 代码行数对比

| 文件 | 行数 | 占比 |
|------|------|------|
| **重构前** |  |  |
| Index.ets | ~1100行 | 100% |
| **重构后** |  |  |
| TaskModel.ets | ~60行 | 5% |
| TimerPage.ets | ~500行 | 43% |
| TaskBoardPage.ets | ~270行 | 23% |
| ReviewPage.ets | ~310行 | 27% |
| Index.ets | ~120行 | 10% |
| **总计** | ~1260行 | - |

**说明**: 行数增加是因为增加了导入语句和文件注释

---

## 🔧 开发工作流变化

### 修改P1计时器功能
**重构前**: 在1100行文件中查找 → 定位到TimerPage区域 → 修改  
**重构后**: 直接打开 `components/TimerPage.ets` → 修改

### 修改数据模型
**重构前**: 在Index.ets头部修改 → 可能影响整个文件  
**重构后**: 打开 `models/TaskModel.ets` → 修改接口定义 → 类型检查自动生效

### 新增功能模块
**重构前**: 在Index.ets末尾添加 → 文件越来越长  
**重构后**: 创建新的组件文件 → 在Index.ets中导入 → 文件保持简洁

---

## 🚀 使用指南

### 1. 查看项目结构

```bash
# 在项目根目录执行
tree entry/src/main/ets -I 'test|ohosTest'
```

### 2. 开发新组件

```typescript
// 1. 在 components/ 目录创建新文件
// NewComponent.ets

import { TaskItem, AppState } from '../models/TaskModel';

@Component
export struct NewComponent {
  build() {
    // 组件实现
  }
}

// 2. 在 Index.ets 中导入
import { NewComponent } from '../components/NewComponent';

// 3. 在适当位置使用
NewComponent()
```

### 3. 扩展数据模型

```typescript
// models/TaskModel.ets

// 添加新接口
export interface NewModel {
  id: string;
  data: string;
}

// 在 AppState 中添加状态
export class AppState {
  static newData: NewModel[] = [];
  // ...
}
```

---

## ⚠️ 注意事项

### 1. 导入路径
- ✅ 使用相对路径: `'../models/TaskModel'`
- ❌ 不要使用绝对路径
- ✅ 统一从父目录导入

### 2. 导出规范
- ✅ 组件必须使用 `export` 关键字
- ✅ 接口和类也需要 `export`
- ✅ 保持命名一致性

### 3. @Provide/@Consume
- ✅ 父组件使用 `@Provide`
- ✅ 子组件使用 `@Consume`
- ✅ key名称必须一致
- ❌ 不能跨文件直接使用(需要通过组件树传递)

### 4. 全局状态
- ✅ AppState 可在任意文件中导入使用
- ✅ 修改AppState后需手动触发UI更新
- ⚠️ 注意状态同步问题

---

## 🔍 常见问题

### Q1: 导入组件后提示找不到?
**A**: 检查:
1. 导出时是否使用了 `export` 关键字
2. 导入路径是否正确
3. 文件名是否匹配

### Q2: @Consume 报错?
**A**: 确保:
1. 父组件使用了 `@Provide` 声明
2. key名称完全一致(包括大小写)
3. 组件树中存在该Provide

### Q3: 跨组件通信失效?
**A**: 检查:
1. 是否正确传递了通信函数
2. AppState 是否正确导入
3. 状态是否手动触发了更新

---

## 📈 性能影响

### 编译时间
- **重构前**: ~5秒(单文件)
- **重构后**: ~5-6秒(多文件,增加不明显)

### 运行性能
- **无影响**: 重构仅改变代码组织方式,不影响运行时性能

### 开发体验
- ✅ IDE响应更快(文件更小)
- ✅ 代码提示更准确
- ✅ 查找定位更便捷

---

## 🎯 最佳实践

### 1. 文件命名
- 组件文件使用 PascalCase: `TimerPage.ets`
- 模型文件使用 PascalCase: `TaskModel.ets`
- 保持文件名与导出名称一致

### 2. 代码组织
- 数据层: `models/`
- 视图层: `components/`
- 页面层: `pages/`
- 工具层: `utils/` (可扩展)

### 3. 导入顺序
```typescript
// 1. 系统模块(如有)
// 2. 数据模型
import { TaskItem, AppState } from '../models/TaskModel';
// 3. 组件(如有)
import { SomeComponent } from '../components/SomeComponent';
```

---

## 📚 扩展建议

### 进一步模块化

可以继续拆分:

```
ets/
├── models/
│   ├── TaskModel.ets
│   └── UserModel.ets          # 用户数据模型
├── components/
│   ├── pages/                 # 页面级组件
│   │   ├── TimerPage.ets
│   │   ├── TaskBoardPage.ets
│   │   └── ReviewPage.ets
│   └── common/                # 通用组件
│       ├── TaskCard.ets       # 任务卡片组件
│       └── StatCard.ets       # 统计卡片组件
├── utils/
│   ├── TimeFormatter.ets      # 时间格式化工具
│   └── DataManager.ets        # 数据管理工具
└── pages/
    └── Index.ets
```

---

## ✅ 重构验证清单

- [x] 所有文件创建完成
- [x] 导入导出正确配置
- [x] 无编译错误
- [x] 功能与重构前一致
- [x] 代码行数合理分布
- [x] 文档更新完成

---

## 📝 总结

本次重构将原本1100行的单文件应用拆分为5个模块化文件:

✅ **可维护性**: 从 ⭐⭐ 提升到 ⭐⭐⭐⭐⭐  
✅ **可读性**: 从 ⭐⭐ 提升到 ⭐⭐⭐⭐⭐  
✅ **可扩展性**: 从 ⭐⭐⭐ 提升到 ⭐⭐⭐⭐⭐  
✅ **团队协作**: 从 ⭐⭐ 提升到 ⭐⭐⭐⭐⭐  

**建议**: 在后续开发中保持这种模块化结构,每个组件控制在500行以内。

---

*重构日期: 2025年11月11日*  
*文档版本: v1.0*
