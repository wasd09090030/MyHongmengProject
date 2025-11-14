import { TaskItem, AppState, DataStorage } from '../models/TaskModel';

// 时间分布数据接口
interface TimeDistributionItem {
  label: string;
  hours: number;
  color: string;
}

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
    console.info('Before update - this.completedTasksList.length: ' + this.completedTasksList.length);
    console.info('Before update - this.totalTime: ' + this.totalTime);
    console.info('Before update - this.completedCount: ' + this.completedCount);
    
    this.totalTime = this.calculateTotalTime();
    this.completedCount = AppState.completedTasks.length;
    this.averageTime = this.calculateAverageTime();
    this.efficiencyRate = this.calculateEfficiencyRate();
    this.completedTasksList = AppState.completedTasks.slice(); // 创建新数组触发ForEach更新
    this.forceRefresh++; // 触发强制刷新
    
    console.info('After update - this.totalTime: ' + this.totalTime);
    console.info('After update - this.completedCount: ' + this.completedCount);
    console.info('After update - this.averageTime: ' + this.averageTime);
    console.info('After update - this.efficiencyRate: ' + this.efficiencyRate);
    console.info('After update - this.completedTasksList.length: ' + this.completedTasksList.length);
    console.info('After update - this.forceRefresh: ' + this.forceRefresh);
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
          
          Text(this.getMotivationalText())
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
        // 刷新按钮
        Row({ space: 12 }) {
          // 测试按钮：添加模拟任务
          Button() {
            Row({ space: 6 }) {
              SymbolGlyph($r('sys.symbol.plus_circle'))
                .fontSize(18)
              Text('测试任务')
                .fontSize(14)
                .fontColor('#ff34c759')
            }
          }
          .height(36)
          .padding({ left: 16, right: 16 })
          .backgroundColor('#F1F3F5')
          .borderRadius(18)
          .onClick(() => {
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
          })

          Blank()
          Button() {
            Row({ space: 6 }) {
              SymbolGlyph($r('sys.symbol.arrow_clockwise'))
                .fontSize(18)
              Text('刷新统计')
                .fontSize(14)
                .fontColor('#ff2a89e7')
            }
          }
          .height(36)
          .padding({ left: 16, right: 16 })
          .backgroundColor('#F1F3F5')
          .borderRadius(18)
          .onClick(async () => {
            console.info('========================================');
            console.info('ReviewPage: Manual refresh button clicked');
            console.info('Before reload - AppState.completedTasks.length: ' + AppState.completedTasks.length);
            
            // 直接从存储重新加载已完成任务数据
            AppState.completedTasks = await DataStorage.loadCompletedTasks();
            AppState.tasks = await DataStorage.loadTasks();
            
            console.info('After reload - AppState.completedTasks.length: ' + AppState.completedTasks.length);
            console.info('AppState.completedTasks content:');
            AppState.completedTasks.forEach((task, index) => {
              console.info(`  [${index}] ${task.name} - actual: ${task.actualTime}s, estimated: ${task.estimatedTime}s`);
            });
            
            // 然后更新统计
            this.updateAllStatistics();
            console.info('ReviewPage: Manual refresh completed');
            console.info('========================================');
          })
        }
        .width('100%')

        // 核心统计卡片 - 大卡片样式
        this.HeroStatCard();

        // 时间分布图
        this.TimeDistributionChart();

        // 效率趋势
        this.EfficiencyTrendCard();

        // 成就徽章墙
        this.AchievementBadges();
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  // 历史视图
  @Builder
  HistoryView() {
    Column() {
      // 筛选选项
      Row({ space: 12 }) {
        this.FilterChip('全部', 'all')
        this.FilterChip('本周', 'week')
        this.FilterChip('本月', 'month')
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })

      // 历史记录列表
      if (this.getFilteredTasks().length === 0) {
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
          ForEach(this.getFilteredTasks(), (task: TaskItem, index: number) => {
            ListItem() {
              this.EnhancedHistoryCard(task, index)
            }
          })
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
          this.updateAllStatistics(); // 更新统计数据
        })
      }
    }
    .width('100%')
    .height('100%')
  }

  // 筛选按钮
  @Builder
  FilterChip(label: string, mode: 'all' | 'week' | 'month') {
    Button(label)
      .fontSize(14)
      .height(36)
      .padding({ left: 20, right: 20 })
      .backgroundColor(this.filterMode === mode ? '#007DFF' : '#F1F3F5')
      .fontColor(this.filterMode === mode ? Color.White : '#666666')
      .borderRadius(18)
      .onClick(() => {
        this.filterMode = mode;
      })
  }

  // 主统计卡片 - 英雄卡片
  @Builder
  HeroStatCard() {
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
    .opacity(this.forceRefresh >= 0 ? 1 : 0) // 使用 forceRefresh 触发重新渲染
  }

  // 时间分布图
  @Builder
  TimeDistributionChart() {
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

      // 简单的柱状图可视化
      Column({ space: 8 }) {
        ForEach(this.getTimeDistribution(), (item: TimeDistributionItem) => {
          Row({ space: 12 }) {
            Text(item.label)
              .fontSize(14)
              .fontColor('#666666')
              .width(60)
            
            Stack({ alignContent: Alignment.Start }) {
              // 背景条
              Row()
                .width('100%')
                .height(24)
                .backgroundColor('#F0F0F0')
                .borderRadius(12)
              
              // 数据条
              Row()
                .width(`${Math.min(item.hours / this.getMaxHours() * 100, 100)}%`)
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
  }

  // 效率趋势卡片
  @Builder
  EfficiencyTrendCard() {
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
          Text(this.getAheadCount().toString())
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
          Text(this.getOnTimeCount().toString())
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
          Text(this.getDelayedCount().toString())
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
  }

  // 成就徽章墙
  @Builder
  AchievementBadges() {
    Column({ space: 12 }) {
      Row() {
        Text('成就徽章')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        SymbolGlyph($r('sys.symbol.rosette'))
          .fontSize(20)
          .fontColor(['#FFD700'])
      }
      .width('100%')

      Grid() {
        GridItem() {
          this.BadgeItem('首次专注', 'flame_fill', this.completedTasksList.length >= 1, '#FF6B6B')
        }
        GridItem() {
          this.BadgeItem('连续7天', 'calendar_badge_clock', false, '#4ECDC4')
        }
        GridItem() {
          this.BadgeItem('时间大师', 'clock_fill', this.completedTasksList.length >= 10, '#FFD700')
        }
        GridItem() {
          this.BadgeItem('效率之王', 'bolt_fill', this.getOnTimeCount() >= 5, '#007DFF')
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .width('100%')
      .height(200)
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  BadgeItem(title: string, icon: string, unlocked: boolean, color: string) {
    Column({ space: 8 }) {
      SymbolGlyph($r(`sys.symbol.${icon}`))
        .fontSize(40)
        .fontColor([unlocked ? color : '#CCCCCC'])
        .opacity(unlocked ? 1 : 0.3)
      
      Text(title)
        .fontSize(12)
        .fontColor(unlocked ? '#333333' : '#CCCCCC')
        .fontWeight(unlocked ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor(unlocked ? '#F8F8F8' : '#FAFAFA')
    .borderRadius(12)
    .border({ width: unlocked ? 2 : 1, color: unlocked ? color : '#EEEEEE' })
    .justifyContent(FlexAlign.Center)
  }

  // 增强版历史卡片
  @Builder
  EnhancedHistoryCard(task: TaskItem, index: number) {
    Row({ space: 16 }) {
      // 序号和图标
      Column({ space: 4 }) {
        SymbolGlyph($r('sys.symbol.checkmark_circle_fill'))
          .fontSize(32)
          .fontColor([this.getEfficiencyColor(task)])
        
        Text(`#${this.completedTasksList.length - index}`)
          .fontSize(12)
          .fontColor('#999999')
      }

      Column({ space: 12 }) {
        // 任务名称和时间
        Row() {
          Text(task.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          
          Text(this.formatDate(task.completedTime!))
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')

        // 时间对比和效率标签
        Row({ space: 12 }) {
          Row({ space: 4 }) {
            SymbolGlyph($r('sys.symbol.clock'))
              .fontSize(14)
              .fontColor(['#666666'])
            Text(`${Math.floor(task.estimatedTime / 60)}分`)
              .fontSize(13)
              .fontColor('#666666')
          }

          SymbolGlyph($r('sys.symbol.arrow_right'))
            .fontSize(12)
            .fontColor(['#CCCCCC'])

          Row({ space: 4 }) {
            SymbolGlyph($r('sys.symbol.timer'))
              .fontSize(14)
              .fontColor([this.getEfficiencyColor(task)])
            Text(`${Math.floor((task.actualTime || 0) / 60)}分`)
              .fontSize(13)
              .fontColor(this.getEfficiencyColor(task))
              .fontWeight(FontWeight.Medium)
          }

          Blank()

          // 效率标签
          Text(this.getEfficiencyLabel(task))
            .fontSize(11)
            .fontColor(Color.White)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor(this.getEfficiencyColor(task))
            .borderRadius(8)
        }
        .width('100%')
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: '#00000008',
      offsetY: 2
    })
  }

  @Builder
  StatisticsSummary() {
    Column() {
      Grid() {
        GridItem() {
          this.StatCard('总时长', this.totalTime, '小时')
        }

        GridItem() {
          this.StatCard('任务数', this.completedCount.toString(), '个')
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

  // 获取激励文案
  getMotivationalText(): string {
    const count = this.completedTasksList.length;
    if (count === 0) return '开始你的专注之旅';
    if (count < 5) return '很好的开始,继续保持!';
    if (count < 10) return '专注力正在养成中';
    if (count < 20) return '你已经是时间管理高手了!';
    return '坚持让你成为更好的自己';
  }

  // 获取时间分布数据
  getTimeDistribution(): TimeDistributionItem[] {
    const distribution: TimeDistributionItem[] = [
      { label: '今天', hours: 0, color: '#007DFF' },
      { label: '昨天', hours: 0, color: '#5AC8FA' },
      { label: '本周', hours: 0, color: '#34C759' },
      { label: '本月', hours: 0, color: '#FF9500' }
    ];

    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    this.completedTasksList.forEach(task => {
      const elapsed = now - (task.completedTime || 0);
      const hours = (task.actualTime || 0) / 3600;

      if (elapsed < dayMs) {
        distribution[0].hours += hours;
        distribution[2].hours += hours;
        distribution[3].hours += hours;
      } else if (elapsed < 2 * dayMs) {
        distribution[1].hours += hours;
        distribution[2].hours += hours;
        distribution[3].hours += hours;
      } else if (elapsed < 7 * dayMs) {
        distribution[2].hours += hours;
        distribution[3].hours += hours;
      } else if (elapsed < 30 * dayMs) {
        distribution[3].hours += hours;
      }
    });

    return distribution;
  }

  getMaxHours(): number {
    const dist = this.getTimeDistribution();
    return Math.max(...dist.map(d => d.hours), 1);
  }

  // 获取效率统计
  getAheadCount(): number {
    return this.completedTasksList.filter(t => {
      if (!t.actualTime) return false;
      return t.estimatedTime / t.actualTime > 1.1;
    }).length;
  }

  getOnTimeCount(): number {
    return this.completedTasksList.filter(t => {
      if (!t.actualTime) return false;
      const ratio = t.estimatedTime / t.actualTime;
      return ratio >= 0.9 && ratio <= 1.1;
    }).length;
  }

  getDelayedCount(): number {
    return this.completedTasksList.filter(t => {
      if (!t.actualTime) return false;
      return t.estimatedTime / t.actualTime < 0.9;
    }).length;
  }

  // 获取效率标签
  getEfficiencyLabel(task: TaskItem): string {
    if (!task.actualTime) return '未知';
    const ratio = task.estimatedTime / task.actualTime;
    if (ratio >= 0.9 && ratio <= 1.1) return '准时';
    if (ratio < 0.9) return '延时';
    return '提前';
  }

  // 辅助方法 - 从本地副本获取过滤后的任务
  getFilteredTasks(): TaskItem[] {
    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    switch (this.filterMode) {
      case 'week':
        return this.completedTasksList.filter(t => now - (t.completedTime || 0) <= 7 * dayMs);
      case 'month':
        return this.completedTasksList.filter(t => now - (t.completedTime || 0) <= 30 * dayMs);
      default:
        return this.completedTasksList;
    }
  }

  // 计算方法 - 返回计算结果供@State变量使用
  calculateTotalTime(): string {
    const totalSeconds = AppState.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    const result = (totalSeconds / 3600).toFixed(1);
    console.info('calculateTotalTime: totalSeconds=' + totalSeconds + ', result=' + result);
    return result;
  }

  calculateAverageTime(): string {
    if (AppState.completedTasks.length === 0) return '0';
    const totalSeconds = AppState.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    const result = Math.floor(totalSeconds / AppState.completedTasks.length / 60).toString();
    console.info('calculateAverageTime: totalSeconds=' + totalSeconds + ', count=' + AppState.completedTasks.length + ', result=' + result);
    return result;
  }

  calculateEfficiencyRate(): string {
    if (AppState.completedTasks.length === 0) return '0';
    let totalEfficiency = 0;
    AppState.completedTasks.forEach(task => {
      if (task.actualTime && task.actualTime > 0) {
        totalEfficiency += (task.estimatedTime / task.actualTime) * 100;
      }
    });
    return (totalEfficiency / AppState.completedTasks.length).toFixed(0);
  }

  // 保留旧的getter方法用于StatisticsSummary(如果还在使用)
  getTotalTime(): string {
    return this.totalTime;
  }

  getAverageTime(): string {
    return this.averageTime;
  }

  getEfficiencyRate(): string {
    return this.efficiencyRate;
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
