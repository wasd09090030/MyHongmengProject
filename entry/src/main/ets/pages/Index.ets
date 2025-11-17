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
import { UserManager } from '../models/UserModel';
import { common } from '@kit.AbilityKit';
import router from '@ohos.router';

@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @Provide('switchToTimerSignal') switchToTimerSignal: number = 0; // 使用数字信号触发切换
  @Provide('taskUpdateSignal') taskUpdateSignal: number = 0; // 任务更新信号 - 改用@Provide
  @State dataLoaded: boolean = false; // 数据加载状态
  @State currentUser: string = ''; // 当前用户

  aboutToAppear() {
    this.initializeApp();
  }

  async initializeApp() {
    try {
      this.dataLoaded = false;
      const context = getContext(this) as common.UIAbilityContext;
      await UserManager.init(context);
      const loggedIn = await UserManager.isLoggedIn();
      if (!loggedIn) {
        router.replaceUrl({ url: 'pages/Login' });
        return;
      }

      const username = await UserManager.getCurrentUser();
      this.currentUser = username ? username : '';

      await AppState.loadData(context);
      this.dataLoaded = true;
      this.taskUpdateSignal++;
      console.info('Index initialized for user:', this.currentUser);
    } catch (err) {
      console.error('Init app error:', JSON.stringify(err));
      this.dataLoaded = true;
    }
  }

  // 退出登录
  async handleLogout() {
    await UserManager.logout();
    this.currentUser = '';
    this.dataLoaded = false;
    this.currentTabIndex = 0;
    router.replaceUrl({ url: 'pages/Login' });
    console.info('User logged out');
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
    Column() {
      if (!this.dataLoaded) {
        LoadingProgress()
          .width(40)
          .height(40)
          .color('#007DFF')
        Text('加载数据中...')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 12 })
      } else {
        // 顶部用户信息栏
        Row() {
          Row({ space: 8 }) {
            SymbolGlyph($r('sys.symbol.person_crop_circle_fill'))
              .fontSize(20)
              .fontColor(['#007DFF'])
            
            Text(this.currentUser)
              .fontSize(16)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
          }
          .layoutWeight(1)

          Button('退出登录')
            .fontSize(14)
            .height(32)
            .padding({ left: 16, right: 16 })
            .type(ButtonType.Normal)
            .backgroundColor('#FF3B30')
            .borderRadius(16)
            .onClick(() => {
              this.handleLogout();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
        .backgroundColor(Color.White)
        .shadow({
          radius: 4,
          color: '#10000000',
          offsetY: 2
        })

        // 主内容 - Tabs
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
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(this.dataLoaded ? FlexAlign.Start : FlexAlign.Center)
    .backgroundColor('#F5F5F5')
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