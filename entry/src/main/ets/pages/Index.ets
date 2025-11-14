/**
 * 高效时间管理工具箱 - 主入口
 * 包含三个核心页面:
 * P1: 计时器与秒表
 * P2: 专注任务板
 * P3: 回顾分析
 */

import { TaskItem, AppState } from '../models/TaskModel';
import { TimerPage } from '../components/TimerPage';
import { TaskBoardPage } from '../components/TaskBoardPage';
import { ReviewPage } from '../components/ReviewPage';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @Provide('switchToTimerSignal') switchToTimerSignal: number = 0; // 使用数字信号触发切换
  @Provide('taskUpdateSignal') taskUpdateSignal: number = 0; // 任务更新信号 - 改用@Provide
  @State dataLoaded: boolean = false; // 数据加载状态

  aboutToAppear() {
    // 加载持久化数据
    this.loadData();
  }

  async loadData() {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await AppState.loadData(context);
      this.dataLoaded = true;
      // 触发一次更新信号,让所有页面刷新
      this.taskUpdateSignal++;
      console.info('Data loaded successfully in Index');
    } catch (err) {
      console.error('Failed to load data: ' + JSON.stringify(err));
      this.dataLoaded = true; // 即使失败也显示UI
    }
  }

  // 切换到计时器页面并设置任务
  switchToTimer(task: TaskItem) {
    AppState.currentTask = task;
    this.currentTabIndex = 0; // 切换到P1
    this.switchToTimerSignal++; // 触发信号
  }

  // 通知任务列表更新
  notifyTaskUpdate() {
    this.taskUpdateSignal++;
    console.info('Index: notifyTaskUpdate called, taskUpdateSignal = ' + this.taskUpdateSignal);
  }

  build() {
    Tabs({ index: $$this.currentTabIndex, barPosition: BarPosition.End }) {
      TabContent() {
        TimerPage({ onTaskComplete: (): void => this.notifyTaskUpdate() });
      }
      .tabBar(this.TabBuilder(0, '计时工具', $r('sys.symbol.clock')))

      TabContent() {
        TaskBoardPage({ onSwitchToTimer: (task: TaskItem): void => this.switchToTimer(task) });
      }
      .tabBar(this.TabBuilder(1, '专注任务', $r('sys.symbol.checkmark_circle_fill')))

      TabContent() {
        ReviewPage();
      }
      .tabBar(this.TabBuilder(2, '回顾分析', $r('sys.symbol.satellite_map_fill')))
    }
    .barMode(BarMode.Fixed)
    .animationDuration(300)
    .onChange((index: number) => {
      this.currentTabIndex = index;
    })
  }

  @Builder
  TabBuilder(index: number, title: string, icon: Resource) {
    Column() {
      SymbolGlyph(icon)
        .fontSize(24)
        .fontColor([this.currentTabIndex === index ? '#007DFF' : '#99000000'])

      Text(title)
        .fontSize(12)
        .fontColor(this.currentTabIndex === index ? '#007DFF' : '#99000000')
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}