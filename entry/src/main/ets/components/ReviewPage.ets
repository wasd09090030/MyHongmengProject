import { TaskItem, AppState } from '../models/TaskModel';

// ==================== P3: 回顾分析页面 ====================
@Component
export struct ReviewPage {
  @State completedTasks: TaskItem[] = AppState.completedTasks;
  @State filterMode: 'all' | 'week' | 'month' = 'all';
  @State totalTime: string = '0.0';
  @State taskCount: string = '0';
  @State averageTime: string = '0';
  @State efficiencyRate: string = '0';
  
  // 监听任务更新信号
  @Consume('taskUpdateSignal') taskUpdateSignal: number;

  aboutToAppear() {
    this.updateStatistics();
  }

  aboutToRecycle(): void {
    // 组件即将被复用时调用
    this.completedTasks = AppState.completedTasks.slice();
    this.updateStatistics();
  }

  // 重写 build 方法
  build() {
    // 通过读取 taskUpdateSignal 建立依赖,当它变化时触发重新渲染
    let signalValue = this.taskUpdateSignal;
    // 检查数据是否需要更新
    let needsUpdate = AppState.completedTasks.length !== this.completedTasks.length ||
                      (AppState.completedTasks.length > 0 && 
                       AppState.completedTasks[AppState.completedTasks.length - 1] !== 
                       this.completedTasks[this.completedTasks.length - 1]);
    
    if (needsUpdate) {
      // 使用 setTimeout 异步更新状态,避免在 build 中直接修改状态
      setTimeout(() => {
        this.completedTasks = AppState.completedTasks.slice();
        this.updateStatistics();
      }, 0);
    }
    
    this.buildContent();
  }

  @Builder
  buildContent() {
    Column() {
      // 标题栏
      Row() {
        Text('回顾分析')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 10 })

      // 统计摘要
      this.StatisticsSummary();

      // 筛选选项
      Row() {
        Button('全部')
          .fontSize(14)
          .type(this.filterMode === 'all' ? ButtonType.Normal : ButtonType.Capsule)
          .backgroundColor(this.filterMode === 'all' ? '#007DFF' : '#F1F3F5')
          .fontColor(this.filterMode === 'all' ? Color.White : Color.Black)
          .onClick(() => {
            this.filterMode = 'all';
          })

        Button('本周')
          .fontSize(14)
          .type(this.filterMode === 'week' ? ButtonType.Normal : ButtonType.Capsule)
          .backgroundColor(this.filterMode === 'week' ? '#007DFF' : '#F1F3F5')
          .fontColor(this.filterMode === 'week' ? Color.White : Color.Black)
          .onClick(() => {
            this.filterMode = 'week';
          })

        Button('本月')
          .fontSize(14)
          .type(this.filterMode === 'month' ? ButtonType.Normal : ButtonType.Capsule)
          .backgroundColor(this.filterMode === 'month' ? '#007DFF' : '#F1F3F5')
          .fontColor(this.filterMode === 'month' ? Color.White : Color.Black)
          .onClick(() => {
            this.filterMode = 'month';
          })
      }
      .width('90%')
      .justifyContent(FlexAlign.SpaceEvenly)
      .margin({ top: 10, bottom: 15 })

      // 历史记录列表
      if (this.getFilteredTasks().length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.satellite_map_fill'))
            .fontSize(80)
            .fontColor(['#CCCCCC'])

          Text('暂无完成记录')
            .fontSize(18)
            .fontColor('#999999')
            .margin({ top: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 10 }) {
          ForEach(this.getFilteredTasks(), (task: TaskItem) => {
            ListItem() {
              this.HistoryCard(task);
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 20, right: 20 })
      }

      // 清除数据按钮
      if (this.completedTasks.length > 0) {
        Button('清除历史数据')
          .width('90%')
          .margin({ top: 10, bottom: 20 })
          .backgroundColor('#FF3B30')
          .onClick(() => {
            AppState.completedTasks = [];
            this.completedTasks = [];
            this.updateStatistics(); // 更新统计数据
          })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 更新统计数据
  updateStatistics() {
    this.totalTime = this.getTotalTime();
    this.taskCount = this.completedTasks.length.toString();
    this.averageTime = this.getAverageTime();
    this.efficiencyRate = this.getEfficiencyRate();
  }

  @Builder
  StatisticsSummary() {
    Column() {
      Grid() {
        GridItem() {
          this.StatCard('总时长', this.totalTime, '小时')
        }

        GridItem() {
          this.StatCard('任务数', this.taskCount, '个')
        }

        GridItem() {
          this.StatCard('平均时长', this.averageTime, '分钟')
        }

        GridItem() {
          this.StatCard('效率指数', this.efficiencyRate, '%')
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .width('90%')
      .height(200)
    }
    .width('100%')
    .margin({ bottom: 20 })
  }

  @Builder
  StatCard(title: string, value: string, unit: string) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 8 })

      Row() {
        Text(value)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#007DFF')

        Text(unit)
          .fontSize(14)
          .fontColor('#999999')
          .margin({ left: 4 })
      }
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  HistoryCard(task: TaskItem) {
    Column() {
      // 任务名称和完成时间
      Row() {
        Text(task.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(this.formatDate(task.completedTime!))
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 时间对比
      Row() {
        Column() {
          Text('预估')
            .fontSize(12)
            .fontColor('#666666')
          Text(`${Math.floor(task.estimatedTime / 60)}分`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
        }

        Column() {
          Text('实际')
            .fontSize(12)
            .fontColor('#666666')
          Text(`${Math.floor((task.actualTime || 0) / 60)}分`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getEfficiencyColor(task))
        }
        .margin({ left: 30 })

        Blank()

        // 效率进度条
        Column() {
          Text('效率')
            .fontSize(12)
            .fontColor('#666666')
          Progress({
            value: Math.min(task.estimatedTime, task.actualTime || 0),
            total: Math.max(task.estimatedTime, task.actualTime || 0),
            type: ProgressType.Linear
          })
            .width(80)
            .color(this.getEfficiencyColor(task))
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  // 辅助方法
  getFilteredTasks(): TaskItem[] {
    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    switch (this.filterMode) {
      case 'week':
        return this.completedTasks.filter(t => now - (t.completedTime || 0) <= 7 * dayMs);
      case 'month':
        return this.completedTasks.filter(t => now - (t.completedTime || 0) <= 30 * dayMs);
      default:
        return this.completedTasks;
    }
  }

  getTotalTime(): string {
    const totalSeconds = this.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    return (totalSeconds / 3600).toFixed(1);
  }

  getAverageTime(): string {
    if (this.completedTasks.length === 0) return '0';
    const totalSeconds = this.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    return Math.floor(totalSeconds / this.completedTasks.length / 60).toString();
  }

  getEfficiencyRate(): string {
    if (this.completedTasks.length === 0) return '0';
    let totalEfficiency = 0;
    this.completedTasks.forEach(task => {
      if (task.actualTime && task.actualTime > 0) {
        totalEfficiency += (task.estimatedTime / task.actualTime) * 100;
      }
    });
    return (totalEfficiency / this.completedTasks.length).toFixed(0);
  }

  getEfficiencyColor(task: TaskItem): ResourceColor {
    if (!task.actualTime) return '#999999';
    const ratio = task.estimatedTime / task.actualTime;
    if (ratio >= 0.9 && ratio <= 1.1) return '#34C759'; // 绿色:高效
    if (ratio < 0.9) return '#FF9500'; // 橙色:超时
    return '#007DFF'; // 蓝色:提前完成
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    return `${month}-${day} ${hours}:${minutes}`;
  }
}
