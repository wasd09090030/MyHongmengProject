# 开发者文档

## 项目概述

本项目是一个基于 HarmonyOS ArkTS 的时间管理应用,实现了计时器、任务管理和数据分析三大核心功能。

---

## 技术栈

- **开发语言**: ArkTS
- **UI框架**: ArkUI 声明式开发范式
- **API版本**: HarmonyOS API 15 (5.0.3.135)
- **开发工具**: DevEco Studio 5.0+

---

## 项目结构

```
CourseProject/
├── entry/src/main/ets/pages/
│   └── Index.ets                 # 主应用文件(约1100行)
├── entry/src/main/resources/     # 资源文件
├── AppScope/                     # 全局配置
├── README_APP.md                 # 应用说明文档
├── USAGE_GUIDE.md               # 用户使用指南
└── DEVELOPER_GUIDE.md           # 本开发文档
```

---

## 代码架构

### 整体结构

```
Index.ets
├── 数据模型定义
│   ├── TaskItem (任务接口)
│   └── LapRecord (圈数记录接口)
├── 全局状态管理
│   └── AppState (静态类)
├── 主入口组件
│   └── Index (@Entry)
├── P1: 计时器组件
│   └── TimerPage
├── P2: 任务板组件
│   └── TaskBoardPage
└── P3: 回顾组件
    └── ReviewPage
```

---

## 核心组件详解

### 1. Index (主入口组件)

#### 职责
- 管理三个页面的Tabs切换
- 提供页面间通信机制
- 管理全局状态

#### 关键状态
```typescript
@State currentTabIndex: number = 0;  // 当前页面索引
@Provide('switchToTimer') switchToTimerFunc  // 切换到计时器的方法
```

#### 核心方法
```typescript
switchToTimer(task: TaskItem): void
// 功能: 接收任务,切换到P1页面
// 参数: task - 要开始专注的任务对象
// 流程: 设置AppState.currentTask → 切换currentTabIndex
```

---

### 2. TimerPage (P1: 计时器组件)

#### 组件状态

**秒表相关**
```typescript
@State stopwatchTime: number = 0;           // 当前时间(毫秒)
@State stopwatchRunning: boolean = false;   // 是否运行中
@State laps: LapRecord[] = [];              // 圈数记录
private stopwatchInterval: number = -1;     // 定时器ID
```

**倒计时相关**
```typescript
@State timerHours: number = 0;              // 设置: 小时
@State timerMinutes: number = 0;            // 设置: 分钟
@State timerSeconds: number = 0;            // 设置: 秒
@State timerRemaining: number = 0;          // 剩余时间(秒)
@State timerRunning: boolean = false;       // 是否运行中
private timerInterval: number = -1;         // 定时器ID
private timerStartTime: number = 0;         // 开始时间戳
```

#### 核心方法

**秒表方法**
```typescript
startStopwatch(): void
// 启动秒表,使用setInterval每10ms更新一次

pauseStopwatch(): void
// 暂停秒表,清除定时器

resetStopwatch(): void
// 重置秒表,清空圈数记录

recordLap(): void
// 记录圈数,计算圈速和总时间
```

**倒计时方法**
```typescript
startTimer(): void
// 启动倒计时,每秒减1
// 如果timerRemaining为0,先从设置值初始化
// 记录开始时间戳用于计算实际用时

pauseTimer(): void
// 暂停倒计时

cancelTimer(): void
// 取消倒计时,记录任务完成
// 计算实际用时 = 当前时间 - 开始时间
// 更新AppState,移动任务到历史

timerComplete(): void
// 倒计时结束回调
// 与cancelTimer类似,但实际用时等于预估时长
```

**工具方法**
```typescript
setPresetTimer(seconds: number): void
// 设置预设倒计时时长
// 将秒数转换为时/分/秒

formatStopwatchTime(): string
// 格式化秒表时间为 MM:SS.mm

formatTimerTime(): string
// 格式化倒计时为 HH:MM:SS 或 MM:SS
```

#### 生命周期
```typescript
aboutToAppear(): void
// 组件挂载时检查是否有待启动任务
// 如果AppState.currentTask存在,自动切换到倒计时模式并设置时间

aboutToDisappear(): void
// 组件卸载时清除所有定时器
```

---

### 3. TaskBoardPage (P2: 任务板组件)

#### 组件状态
```typescript
@State tasks: TaskItem[] = AppState.tasks;      // 任务列表
@State showAddDialog: boolean = false;          // 是否显示添加对话框
@State newTaskName: string = '';                // 新任务名称
@State newTaskMinutes: number = 25;             // 新任务预估时长(分钟)
@Consume('switchToTimer') switchToTimerFunc;    // 消费主组件提供的切换方法
```

#### 核心方法

```typescript
addTask(): void
// 添加新任务到AppState.tasks
// 生成唯一ID(使用时间戳)
// 转换分钟为秒存储

deleteTask(id: string): void
// 从AppState.tasks中删除指定任务
// 更新本地状态触发UI刷新

startFocus(task: TaskItem): void
// 调用switchToTimerFunc切换到P1
// 传递task对象,P1会自动设置倒计时

resetDialog(): void
// 重置对话框输入状态
```

#### 自定义Builder

```typescript
@Builder TaskCard(task: TaskItem)
// 任务卡片UI
// 显示任务名、预估时长、操作按钮

@Builder AddTaskDialog()
// 添加任务对话框
// 使用bindContentCover绑定
```

---

### 4. ReviewPage (P3: 回顾组件)

#### 组件状态
```typescript
@State completedTasks: TaskItem[] = AppState.completedTasks;
@State filterMode: 'all' | 'week' | 'month' = 'all';
```

#### 核心方法

**数据计算**
```typescript
getFilteredTasks(): TaskItem[]
// 根据filterMode筛选任务
// 'all': 返回全部
// 'week': 最近7天
// 'month': 最近30天

getTotalTime(): string
// 计算总专注时长(小时)
// 累加所有actualTime

getAverageTime(): string
// 计算平均专注时长(分钟)
// 总时长 / 任务数

getEfficiencyRate(): string
// 计算平均效率指数(百分比)
// 每个任务: 预估时长 / 实际时长 * 100
// 取平均值
```

**UI辅助**
```typescript
getEfficiencyColor(task: TaskItem): ResourceColor
// 根据效率返回颜色
// 90%-110%: 绿色(高效)
// <90%: 橙色(超时)
// >110%: 蓝色(提前)

formatDate(timestamp: number): string
// 格式化时间戳为 MM-DD HH:mm
```

#### 自定义Builder

```typescript
@Builder StatisticsSummary()
// 统计摘要区域,包含4个统计卡片

@Builder StatCard(title, value, unit)
// 单个统计卡片

@Builder HistoryCard(task: TaskItem)
// 历史记录卡片
// 显示任务信息、时间对比、效率进度条
```

---

## 数据流设计

### 状态管理: AppState

```typescript
export class AppState {
  static tasks: TaskItem[] = [];            // 待办任务
  static completedTasks: TaskItem[] = [];   // 已完成任务
  static currentTask: TaskItem | null = null;  // 当前专注任务
}
```

**特点**:
- 使用静态类实现全局状态
- 所有组件共享同一份数据
- 无需依赖注入框架

**优点**:
- 简单直观,易于理解
- 适合小型应用
- 无额外依赖

**缺点**:
- 不支持响应式更新(需手动刷新)
- 数据未持久化(重启丢失)

---

### 跨组件通信

#### 方案1: @Provide/@Consume

```typescript
// 父组件(Index)
@Provide('switchToTimer') switchToTimerFunc: (task: TaskItem) => void

// 子组件(TaskBoardPage)
@Consume('switchToTimer') switchToTimerFunc: (task: TaskItem) => void
```

**适用场景**: 深层嵌套组件间通信

---

#### 方案2: 全局静态类

```typescript
// 任意组件
AppState.currentTask = task;
AppState.tasks.push(newTask);
```

**适用场景**: 数据持久化存储,跨页面访问

---

### 数据同步问题

**问题**: AppState修改后,其他页面不会自动刷新

**当前解决方案**:
1. 使用`@State`包装AppState数据
2. 修改后手动更新本地状态

```typescript
// 示例: TaskBoardPage
@State tasks: TaskItem[] = AppState.tasks;

addTask() {
  AppState.tasks.push(newTask);
  this.tasks = AppState.tasks;  // 手动触发更新
}
```

**未来优化**:
- 使用AppStorage实现响应式全局状态
- 引入状态管理库(如自定义ObservableObject)

---

## 关键技术实现

### 1. 计时器精度控制

**秒表**:
```typescript
// 使用Date.now()保证精度
const startTime = Date.now() - this.stopwatchTime;
this.stopwatchInterval = setInterval(() => {
  this.stopwatchTime = Date.now() - startTime;
}, 10);  // 10ms刷新一次,显示精确到百分秒
```

**倒计时**:
```typescript
this.timerInterval = setInterval(() => {
  this.timerRemaining--;
  if (this.timerRemaining <= 0) {
    this.timerComplete();
  }
}, 1000);  // 1秒刷新一次
```

---

### 2. 任务完成时间计算

```typescript
private timerStartTime: number = 0;

startTimer() {
  this.timerStartTime = Date.now();  // 记录开始时间
  // ...
}

cancelTimer() {
  const actualUsedTime = Math.floor((Date.now() - this.timerStartTime) / 1000);
  task.actualTime = actualUsedTime;
  // ...
}
```

**优势**: 不受暂停/继续影响,记录真实用时

---

### 3. 页面切换联动

```typescript
// Index.ets
switchToTimer(task: TaskItem) {
  AppState.currentTask = task;      // 设置当前任务
  this.currentTabIndex = 0;         // 切换到P1
}

// TimerPage.ets
aboutToAppear() {
  if (AppState.currentTask) {       // 检测到任务
    this.mode = 'timer';            // 切换到倒计时模式
    this.setPresetTimer(task.estimatedTime);  // 设置时间
  }
}
```

---

### 4. 对话框实现

使用 `bindContentCover` 实现模态对话框:

```typescript
.bindContentCover($$this.showAddDialog, this.AddTaskDialog(), {
  modalTransition: ModalTransition.DEFAULT
})
```

**优势**:
- 原生模态效果
- 自动管理背景遮罩
- 支持动画过渡

---

### 5. 效率可视化

```typescript
Progress({
  value: Math.min(task.estimatedTime, task.actualTime || 0),
  total: Math.max(task.estimatedTime, task.actualTime || 0),
  type: ProgressType.Linear
})
.color(this.getEfficiencyColor(task))
```

**设计思路**:
- 预估和实际时间中的较小值作为进度
- 较大值作为总量
- 进度条反映效率:接近满格=高效

---

## 性能优化

### 1. 列表渲染优化

```typescript
List({ space: 10 }) {
  ForEach(this.tasks, (task: TaskItem) => {
    ListItem() {
      this.TaskCard(task);
    }
  })
}
```

**建议优化**:
- 使用LazyForEach实现虚拟滚动
- 添加key提升diff性能

---

### 2. 定时器管理

```typescript
aboutToDisappear() {
  clearInterval(this.stopwatchInterval);
  clearInterval(this.timerInterval);
}
```

**关键**: 必须在组件销毁时清理定时器,避免内存泄漏

---

## 待实现功能

### 1. 数据持久化

**方案**: 使用Preferences API

```typescript
import dataPreferences from '@ohos.data.preferences';

// 保存
async saveTasks() {
  const prefs = await dataPreferences.getPreferences(context, 'app_data');
  await prefs.put('tasks', JSON.stringify(AppState.tasks));
  await prefs.flush();
}

// 加载
async loadTasks() {
  const prefs = await dataPreferences.getPreferences(context, 'app_data');
  const data = await prefs.get('tasks', '[]');
  AppState.tasks = JSON.parse(data as string);
}
```

---

### 2. 完成提示

**方案**: 使用Vibrator和多媒体API

```typescript
import vibrator from '@ohos.vibrator';

timerComplete() {
  // 振动提示
  vibrator.vibrate(1000);  // 振动1秒
  
  // TODO: 播放提示音
  // 需要准备音频资源文件
}
```

---

### 3. 任务编辑

**实现思路**:
1. 在TaskCard添加编辑按钮
2. 显示编辑对话框(复用添加对话框)
3. 更新AppState中的对应任务

---

### 4. 统计图表

**方案**: 使用Canvas绘制或引入图表库

```typescript
Canvas(this.context)
  .onReady(() => {
    // 绘制柱状图/折线图
  })
```

---

## 调试技巧

### 1. 日志输出

```typescript
import hilog from '@ohos.hilog';

hilog.info(0x0000, 'App', 'Task added: %{public}s', task.name);
```

---

### 2. 模拟数据

在AppState中添加示例数据便于测试:

```typescript
static tasks: TaskItem[] = [
  { id: '1', name: '测试任务', estimatedTime: 1500, status: 'pending' }
];
```

---

### 3. 时间调试

测试倒计时可以将间隔改为100ms:

```typescript
setInterval(() => {
  this.timerRemaining--;
}, 100);  // 临时改为100ms,正式环境改回1000
```

---

## 代码规范

### 命名约定

- **组件**: PascalCase (TimerPage, TaskCard)
- **方法**: camelCase (startTimer, formatTime)
- **常量**: UPPER_SNAKE_CASE (未使用)
- **接口**: PascalCase (TaskItem, LapRecord)

---

### 注释规范

```typescript
/**
 * 启动倒计时器
 * @description 如果timerRemaining为0,先从设置值初始化
 * @effect 记录开始时间,启动定时器
 */
startTimer(): void {
  // 实现代码
}
```

---

## 常见问题

### Q: 为什么切换页面后计时器继续运行?
**A**: setInterval是异步的,不受页面切换影响。只有clearInterval或应用退出才会停止。

### Q: AppState修改后其他页面为何不更新?
**A**: 静态类不是响应式的。需要手动将AppState数据赋值给@State变量触发更新。

### Q: 如何确保任务ID唯一?
**A**: 当前使用Date.now()生成ID。更严谨的做法是UUID或递增序列。

---

## 扩展阅读

- [HarmonyOS ArkTS开发文档](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-get-started-0000001504769321-V3)
- [ArkUI声明式开发范式](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/arkts-declarative-ui-description-0000001524416537-V3)
- [应用数据持久化](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/data-persistence-by-preferences-0000001505432513-V3)

---

*文档维护: 开发团队*  
*最后更新: 2025年11月11日*
