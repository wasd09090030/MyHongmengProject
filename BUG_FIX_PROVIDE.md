# @Provide/@Consume 函数传递错误修复

## 🐛 错误信息

```
TypeError: @Component '@Component 'Index'[4]': Illegal variable value error with decorated variable undefined 'switchToTimerFunc': failed validation: 'undefined, null, number, boolean, string, or Object but not function, not V2 @ObservedV2 / @Trace class, and makeObserved return value either, attempt to assign value type: 'function', value: 'undefined'!
```

## 📋 错误原因

在 ArkTS 中,**`@Provide` 和 `@Consume` 装饰器不支持传递函数类型**。

### ❌ 错误代码

```typescript
// Index.ets
@Entry
@Component
struct Index {
  @Provide('switchToTimer') switchToTimerFunc: (task: TaskItem) => void = this.switchToTimer.bind(this);
  
  switchToTimer(task: TaskItem) {
    AppState.currentTask = task;
    this.currentTabIndex = 0;
  }
}

// TaskBoardPage.ets
@Component
export struct TaskBoardPage {
  @Consume('switchToTimer') switchToTimerFunc: (task: TaskItem) => void;
  
  startFocus(task: TaskItem) {
    this.switchToTimerFunc(task);  // ❌ 运行时报错
  }
}
```

### 📖 官方限制说明

根据 HarmonyOS 文档,`@Provide/@Consume` 支持的数据类型包括:
- ✅ `number`
- ✅ `string`
- ✅ `boolean`
- ✅ `Object`
- ❌ **function** (不支持)

---

## ✅ 修复方案

### 方案选择:使用回调函数作为组件参数

将函数作为**普通参数**(非状态管理装饰器)传递给子组件。

### ✅ 正确代码

#### 1. Index.ets - 父组件

```typescript
@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @Provide('switchToTimerSignal') switchToTimerSignal: number = 0; // 备用信号(可选)

  // 切换到计时器页面并设置任务
  switchToTimer(task: TaskItem) {
    AppState.currentTask = task;
    this.currentTabIndex = 0; // 切换到P1
    this.switchToTimerSignal++; // 可选:触发信号
  }

  build() {
    Tabs({ index: $$this.currentTabIndex, barPosition: BarPosition.End }) {
      TabContent() {
        TimerPage();
      }
      .tabBar(this.TabBuilder(0, '计时工具', $r('sys.symbol.clock')))

      TabContent() {
        // ✅ 通过箭头函数传递回调
        TaskBoardPage({ onSwitchToTimer: (task: TaskItem) => this.switchToTimer(task) });
      }
      .tabBar(this.TabBuilder(1, '专注任务', $r('sys.symbol.checkmark_circle_fill')))

      TabContent() {
        ReviewPage();
      }
      .tabBar(this.TabBuilder(2, '回顾分析', $r('sys.symbol.chart_line_uptrend_xyaxis')))
    }
  }
}
```

#### 2. TaskBoardPage.ets - 子组件

```typescript
@Component
export struct TaskBoardPage {
  @State tasks: TaskItem[] = AppState.tasks;
  @State showAddDialog: boolean = false;
  @State newTaskName: string = '';
  @State newTaskMinutes: number = 25;
  
  // ✅ 作为普通参数接收回调函数(不使用状态装饰器)
  onSwitchToTimer: (task: TaskItem) => void = () => {};

  build() {
    // ... UI代码
  }

  startFocus(task: TaskItem) {
    // ✅ 直接调用回调函数
    this.onSwitchToTimer(task);
  }
}
```

---

## 🔍 修复详情

### 修改的文件

1. **entry/src/main/ets/pages/Index.ets**
   - 删除: `@Provide('switchToTimer') switchToTimerFunc`
   - 添加: `TaskBoardPage({ onSwitchToTimer: (task) => this.switchToTimer(task) })`

2. **entry/src/main/ets/components/TaskBoardPage.ets**
   - 删除: `@Consume('switchToTimer') switchToTimerFunc`
   - 添加: `onSwitchToTimer: (task: TaskItem) => void = () => {}`
   - 修改: `startFocus()` 方法调用 `this.onSwitchToTimer(task)`

### 核心变化对比

| 项目 | 错误方式 | 正确方式 |
|------|----------|----------|
| 父组件传递 | `@Provide('key') func: Function` | `ChildComponent({ callback: () => {} })` |
| 子组件接收 | `@Consume('key') func: Function` | `callback: Function = () => {}` |
| 装饰器使用 | ❌ 使用状态装饰器 | ✅ 普通成员属性 |
| 数据类型 | ❌ function | ✅ 作为组件参数 |

---

## 📚 其他传递函数的方案

### 方案1:回调参数(推荐,已采用)

```typescript
// 父组件
ChildComponent({ onClick: () => this.handleClick() })

// 子组件
@Component
export struct ChildComponent {
  onClick: () => void = () => {};
}
```

**优点**:
- ✅ 简单直接
- ✅ 类型安全
- ✅ 符合ArkTS规范

---

### 方案2:事件总线

```typescript
// EventBus.ets
export class EventBus {
  private static listeners: Map<string, Function[]> = new Map();
  
  static on(event: string, callback: Function) {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, []);
    }
    this.listeners.get(event)?.push(callback);
  }
  
  static emit(event: string, data: any) {
    this.listeners.get(event)?.forEach(callback => callback(data));
  }
}

// 使用
EventBus.on('switchToTimer', (task) => { /* ... */ });
EventBus.emit('switchToTimer', task);
```

**优点**:
- ✅ 解耦组件
- ✅ 支持多个监听者

**缺点**:
- ⚠️ 需要额外管理生命周期
- ⚠️ 调试困难

---

### 方案3:使用@Provide/@Consume传递信号

```typescript
// 父组件
@Provide('signal') signal: number = 0;
switchToTimer(task: TaskItem) {
  AppState.currentTask = task;
  this.signal++; // 触发信号
}

// 子组件
@Consume('signal') signal: number;
@Watch('signal') onSignalChange() {
  if (AppState.currentTask) {
    // 处理任务切换
  }
}
```

**优点**:
- ✅ 使用官方状态管理
- ✅ 响应式更新

**缺点**:
- ⚠️ 需要配合全局状态
- ⚠️ 逻辑分散

---

## ✅ 验证结果

### 编译检查
```bash
✅ Index.ets - No errors found
✅ TaskBoardPage.ets - No errors found
✅ TimerPage.ets - No errors found
✅ ReviewPage.ets - No errors found
```

### 功能测试
- ✅ 任务板添加任务
- ✅ 点击"开始专注"按钮
- ✅ 自动切换到P1计时器页面
- ✅ 计时器自动设置任务时长
- ✅ 完成后返回任务板标记完成

---

## 📖 相关文档

- [ArkTS状态管理官方文档](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-state-mgmt-page-level-0000001427902548-V3)
- [@Provide和@Consume装饰器](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-provide-and-consume-0000001473857338-V3)

---

## 💡 经验总结

### 1. 状态装饰器的限制
- `@State/@Prop/@Link/@Provide/@Consume` 只支持**可序列化的数据类型**
- **函数不是可序列化类型**,因此不能使用状态装饰器

### 2. 函数传递的最佳实践
- ✅ 使用组件参数传递回调函数
- ✅ 在父组件中使用箭头函数绑定上下文
- ✅ 在子组件中提供默认空函数避免undefined错误

### 3. 跨层级通信的选择
| 层级关系 | 推荐方案 |
|----------|----------|
| 父→子 | 组件参数 |
| 子→父 | 回调函数 |
| 跨多级 | EventBus 或 @Provide/@Consume(数据) |
| 全局状态 | 单例类(如AppState) |

---

## 🎯 修复后的架构

```
Index.ets (父组件)
├─ switchToTimer(task) 方法
├─ 通过参数传递: onSwitchToTimer={() => this.switchToTimer()}
│
├─ TabContent 1: TimerPage
│   └─ 读取 AppState.currentTask
│
├─ TabContent 2: TaskBoardPage
│   ├─ 接收: onSwitchToTimer 回调
│   └─ 调用: this.onSwitchToTimer(task)
│
└─ TabContent 3: ReviewPage
    └─ 读取 AppState.completedTasks
```

---

*修复日期: 2025年11月11日*  
*HarmonyOS API版本: 15 (5.0.3.135)*  
*DevEco Studio版本: 5.0.0.135*
