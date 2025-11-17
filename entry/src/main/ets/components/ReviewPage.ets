import { TaskItem, AppState, DataStorage } from '../models/TaskModel';
import { ReviewViewModel, TimeDistributionItem } from '../viewmodels/ReviewViewModel';
import {
  HeroStatCard,
  TimeDistributionChart,
  EfficiencyTrendCard,
  AchievementBadges,
  EnhancedHistoryCard
} from './review/ReviewCardComponents';
import { ReviewToolbar, FilterChip } from './review/ReviewToolbar';

// ==================== P3: 回顾分析页面 ====================
@Component
export struct ReviewPage {
  @State filterMode: 'all' | 'week' | 'month' = 'all';
  @State selectedTab: number = 0; // 0: 成就, 1: 历史
  
  // 监听任务更新信号 - 改用@Consume从父组件接收
  @Consume('taskUpdateSignal') @Watch('onUpdateSignalChange') taskUpdateSignal: number;
  
  // 本地响应式统计数据
  @State totalTime: string = '0.0';
  @State completedCount: number = 0;
  @State averageTime: string = '0';
  @State efficiencyRate: string = '0';
  
  // 已完成任务的本地副本 - 用于ForEach渲染
  @State completedTasksList: TaskItem[] = [];
  
  // 强制刷新标记
  @State forceRefresh: number = 0;

  aboutToAppear() {
    console.info('ReviewPage: aboutToAppear, completed tasks count: ' + AppState.completedTasks.length);
    this.updateAllStatistics();
  }

  // 当更新信号变化时触发刷新
  onUpdateSignalChange() {
    console.info('ReviewPage: onUpdateSignalChange triggered, taskUpdateSignal = ' + this.taskUpdateSignal);
    console.info('ReviewPage: Before update - completedTasks.length = ' + AppState.completedTasks.length);
    this.updateAllStatistics();
    console.info('ReviewPage: After update - totalTime = ' + this.totalTime + ', completedCount = ' + this.completedCount);
  }

  // 更新所有统计数据
  updateAllStatistics(): void {
    console.info('=== updateAllStatistics START ===');
    console.info('Before update - AppState.completedTasks.length: ' + AppState.completedTasks.length);
    
    this.totalTime = ReviewViewModel.calculateTotalTime();
    this.completedCount = AppState.completedTasks.length;
    this.averageTime = ReviewViewModel.calculateAverageTime();
    this.efficiencyRate = ReviewViewModel.calculateEfficiencyRate();
    this.completedTasksList = AppState.completedTasks.slice();
    this.forceRefresh++;
    
    console.info('After update - completedCount: ' + this.completedCount);
    console.info('=== updateAllStatistics END ===');
  }

  build() {
    this.buildContent();
  }

  @Builder
  buildContent() {
    Column() {
      // 顶部导航标题
      Row() {
        Column() {
          Text('时间成就')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1A1A')
          
          Text(ReviewViewModel.getMotivationalText(this.completedTasksList.length))
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 成就徽章
        if (this.completedTasksList.length >= 10) {
          Column() {
            SymbolGlyph($r('sys.symbol.line_below_arrowtriangle_up_circle_fill'))
              .fontSize(32)
              .fontColor(['#FFD700'])
            Text('专注达人')
              .fontSize(10)
              .fontColor('#FFD700')
          }
        }
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 20, bottom: 16 })

      // Tab切换
      Tabs({ index: this.selectedTab }) {
        TabContent() {
          this.AchievementView()
        }
        .tabBar(this.TabBuilder(0, '成就', 'trophy_fill'))

        TabContent() {
          this.HistoryView()
        }
        .tabBar(this.TabBuilder(1, '历史', 'clock_arrow_circlepath'))
      }
      .barMode(BarMode.Fixed)
      .barPosition(BarPosition.Start)
      .onChange((index: number) => {
        this.selectedTab = index;
      })
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 自定义Tab标签
  @Builder
  TabBuilder(index: number, title: string, icon: string) {
    Column({ space: 4 }) {
      SymbolGlyph($r(`sys.symbol.${icon}`))
        .fontSize(24)
        .fontColor([this.selectedTab === index ? '#007DFF' : '#999999'])
      
      Text(title)
        .fontSize(12)
        .fontColor(this.selectedTab === index ? '#007DFF' : '#999999')
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
  }

  // 成就视图
  @Builder
  AchievementView() {
    Scroll() {
      Column({ space: 16 }) {
        // 工具栏
        ReviewToolbar(
          (): void => this.handleRefresh(),
          (): void => this.handleAddTestTask()
        )

        // 核心统计卡片 - 直接内联以确保 @State 变量更新时 UI 能刷新
        Column() {
          Row() {
            Column({ space: 8 }) {
              Text('累计专注时长')
                .fontSize(14)
                .fontColor('#FFFFFF99')
              
              Row({ space: 4 }) {
                Text(this.totalTime)
                  .fontSize(48)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('小时')
                  .fontSize(16)
                  .fontColor('#FFFFFFCC')
                  .margin({ top: 20 })
              }
              .alignItems(VerticalAlign.Bottom)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            SymbolGlyph($r('sys.symbol.clock_fill'))
              .fontSize(80)
              .fontColor(['#FFFFFF33'])
          }
          .width('100%')

          Divider()
            .color('#FFFFFF22')
            .margin({ top: 20, bottom: 16 })

          Row() {
            Column({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.checkmark_square_on_square_fill'))
                .fontSize(24)
                .fontColor(['#FFFFFFCC'])
              
              Text('完成任务')
                .fontSize(12)
                .fontColor('#FFFFFF99')
              
              Row({ space: 2 }) {
                Text(this.completedCount.toString())
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('个')
                  .fontSize(12)
                  .fontColor('#FFFFFFCC')
              }
            }
            .layoutWeight(1)
            
            Divider()
              .vertical(true)
              .height(40)
              .color('#FFFFFF22')
            
            Column({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.timer'))
                .fontSize(24)
                .fontColor(['#FFFFFFCC'])
              
              Text('平均时长')
                .fontSize(12)
                .fontColor('#FFFFFF99')
              
              Row({ space: 2 }) {
                Text(this.averageTime)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('分钟')
                  .fontSize(12)
                  .fontColor('#FFFFFFCC')
              }
            }
            .layoutWeight(1)
            
            Divider()
              .vertical(true)
              .height(40)
              .color('#FFFFFF22')
            
            Column({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.bolt_fill'))
                .fontSize(24)
                .fontColor(['#FFFFFFCC'])
              
              Text('效率指数')
                .fontSize(12)
                .fontColor('#FFFFFF99')
              
              Row({ space: 2 }) {
                Text(this.efficiencyRate)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('%')
                  .fontSize(12)
                  .fontColor('#FFFFFFCC')
              }
            }
            .layoutWeight(1)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
        }
        .width('100%')
        .padding(24)
        .borderRadius(20)
        .linearGradient({
          angle: 135,
          colors: [[0x007DFF, 0.0], [0x0A59DA, 1.0]]
        })
        .shadow({
          radius: 20,
          color: '#007DFF33',
          offsetY: 8
        })
        .opacity(this.forceRefresh >= 0 ? 1 : 0)

        // 时间分布图 - 直接内联以确保 @State 变量更新时 UI 能刷新
        Column({ space: 12 }) {
          Row() {
            Text('时间分布')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
            Blank()
            SymbolGlyph($r('sys.symbol.doc_text_fill'))
              .fontSize(20)
              .fontColor(['#007DFF'])
          }
          .width('100%')

          Column({ space: 8 }) {
            ForEach(ReviewViewModel.getTimeDistribution(this.completedTasksList), (item: TimeDistributionItem) => {
              Row({ space: 12 }) {
                Text(item.label)
                  .fontSize(14)
                  .fontColor('#666666')
                  .width(60)
                
                Stack({ alignContent: Alignment.Start }) {
                  Row()
                    .width('100%')
                    .height(24)
                    .backgroundColor('#F0F0F0')
                    .borderRadius(12)
                  
                  Row()
                    .width(`${Math.min(item.hours / ReviewViewModel.getMaxHours(ReviewViewModel.getTimeDistribution(this.completedTasksList)) * 100, 100)}%`)
                    .height(24)
                    .backgroundColor(item.color)
                    .borderRadius(12)
                  
                  Text(`${item.hours.toFixed(1)}h`)
                    .fontSize(12)
                    .fontColor(Color.White)
                    .fontWeight(FontWeight.Medium)
                    .margin({ left: 12 })
                }
                .layoutWeight(1)
                .height(24)
              }
              .width('100%')
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)

        // 效率趋势 - 直接内联以确保 @State 变量更新时 UI 能刷新
        Column({ space: 16 }) {
          Row() {
            Text('效率分析')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
            Blank()
            SymbolGlyph($r('sys.symbol.text_clipboard'))
              .fontSize(20)
              .fontColor(['#34C759'])
          }
          .width('100%')

          Row() {
            Column({ space: 8 }) {
              Text(ReviewViewModel.getAheadCount(this.completedTasksList).toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#007DFF')
              
              Text('超预期完成')
                .fontSize(12)
                .fontColor('#666666')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#F8F8F8')
            .borderRadius(12)
            
            Column({ space: 8 }) {
              Text(ReviewViewModel.getOnTimeCount(this.completedTasksList).toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#34C759')
              
              Text('准时完成')
                .fontSize(12)
                .fontColor('#666666')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#F8F8F8')
            .borderRadius(12)
            
            Column({ space: 8 }) {
              Text(ReviewViewModel.getDelayedCount(this.completedTasksList).toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF9500')
              
              Text('延时完成')
                .fontSize(12)
                .fontColor('#666666')
            }
            .layoutWeight(1)
            .padding(12)
            .backgroundColor('#F8F8F8')
            .borderRadius(12)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)

        // 成就徽章墙
        AchievementBadges(
          this.completedTasksList.length,
          ReviewViewModel.getOnTimeCount(this.completedTasksList)
        )
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  // 处理刷新
  handleRefresh() {
    console.info('========================================');
    console.info('ReviewPage: Manual refresh button clicked');
    
    DataStorage.loadCompletedTasks().then(tasks => {
      AppState.completedTasks = tasks;
      return DataStorage.loadTasks();
    }).then(tasks => {
      AppState.tasks = tasks;
      console.info('After reload - completedTasks count: ' + AppState.completedTasks.length);
      this.updateAllStatistics();
      console.info('========================================');
    });
  }

  // 添加测试任务
  handleAddTestTask() {
    console.info('Adding test task with 1 hour duration');
    const testTask: TaskItem = {
      id: 'test_' + Date.now(),
      name: '测试任务(1小时)',
      estimatedTime: 3600,
      actualTime: 3600,
      completedTime: Date.now(),
      status: 'completed'
    };
    AppState.completedTasks.push(testTask);
    AppState.saveAllData();
    this.updateAllStatistics();
  }

  // 历史视图
  @Builder
  HistoryView() {
    Column() {
      // 筛选选项
      Row({ space: 12 }) {
        FilterChip('全部', 'all', this.filterMode, (mode) => { this.filterMode = mode; })
        FilterChip('本周', 'week', this.filterMode, (mode) => { this.filterMode = mode; })
        FilterChip('本月', 'month', this.filterMode, (mode) => { this.filterMode = mode; })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })

      // 历史记录列表
      if (ReviewViewModel.getFilteredTasks(this.completedTasksList, this.filterMode).length === 0) {
        Column({ space: 16 }) {
          SymbolGlyph($r('sys.symbol.calendar_badge_clock'))
            .fontSize(80)
            .fontColor(['#CCCCCC'])

          Text('暂无完成记录')
            .fontSize(18)
            .fontColor('#999999')
          
          Text('完成任务后会显示在这里')
            .fontSize(14)
            .fontColor('#BBBBBB')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(
            ReviewViewModel.getFilteredTasks(this.completedTasksList, this.filterMode),
            (task: TaskItem, index: number) => {
              ListItem() {
                EnhancedHistoryCard(task, index, this.completedTasksList.length)
              }
            }
          )
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 20, right: 20, bottom: 12 })
        .scrollBar(BarState.Auto)
      }

      // 清除数据按钮
      if (this.completedTasksList.length > 0) {
        Button({ type: ButtonType.Normal }) {
          Row({ space: 8 }) {
            SymbolGlyph($r('sys.symbol.trash'))
              .fontSize(16)
              .fontColor([Color.White])
            Text('清除所有历史')
              .fontSize(14)
              .fontColor(Color.White)
          }
        }
        .width('90%')
        .height(44)
        .margin({ top: 8, bottom: 20 })
        .backgroundColor('#FF3B30')
        .borderRadius(12)
        .onClick(() => {
          AppState.completedTasks = [];
          AppState.saveAllData();
          this.updateAllStatistics();
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
