import { TaskItem, LapRecord, AppState } from '../models/TaskModel';

// ==================== P1: 计时器与秒表页面 ====================
@Component
export struct TimerPage {
  @State mode: 'stopwatch' | 'timer' = 'stopwatch';
  // 秒表状态
  @State stopwatchTime: number = 0; // 毫秒
  @State stopwatchRunning: boolean = false;
  @State laps: LapRecord[] = [];
  private stopwatchInterval: number = -1;

  // 计时器状态
  @State timerHours: number = 0;
  @State timerMinutes: number = 0;
  @State timerSeconds: number = 0;
  @State timerRemaining: number = 0; // 秒
  @State timerRunning: boolean = false;
  private timerInterval: number = -1;
  private timerStartTime: number = 0; // 记录计时器开始时间,用于计算实际用时

  // 当前任务(响应式)
  @State currentTask: TaskItem | null = null;

  // 预设时长(秒)
  private presets: number[] = [5 * 60, 10 * 60, 25 * 60, 45 * 60];

  // 监听来自父组件的切换信号
  @Consume('switchToTimerSignal') @Watch('onTaskSwitch') switchToTimerSignal: number;
  
  // 任务完成回调
  onTaskComplete: () => void = () => {};

  // 监听任务变化
  aboutToAppear() {
    // 检查是否有待启动的任务
    this.checkAndSetupTask();
  }

  // 当信号变化时调用
  onTaskSwitch() {
    this.checkAndSetupTask();
  }

  // 检查并设置任务
  checkAndSetupTask() {
    if (AppState.currentTask) {
      this.mode = 'timer';
      const task = AppState.currentTask;
      this.currentTask = task; // 更新响应式状态
      // 停止当前计时器
      if (this.timerRunning) {
        this.pauseTimer();
      }
      // 设置新的计时器时长
      this.setPresetTimer(task.estimatedTime);
      // 可选:自动开始计时
      // this.startTimer();
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text(this.mode === 'stopwatch' ? '秒表' : '倒计时')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 20, bottom: 16 })

      // 模式切换
      Row({ space: 12 }) {
        Button('秒表')
          .fontSize(16)
          .height(44)
          .layoutWeight(1)
          .type(ButtonType.Normal)
          .backgroundColor(this.mode === 'stopwatch' ? '#007DFF' : '#F1F3F5')
          .fontColor(this.mode === 'stopwatch' ? Color.White : '#333333')
          .borderRadius(12)
          .shadow(this.mode === 'stopwatch' ? {
            radius: 8,
            color: '#007DFF33',
            offsetY: 4
          } : null)
          .onClick(() => {
            this.switchMode('stopwatch');
          })

        Button('倒计时')
          .fontSize(16)
          .height(44)
          .layoutWeight(1)
          .type(ButtonType.Normal)
          .backgroundColor(this.mode === 'timer' ? '#007DFF' : '#F1F3F5')
          .fontColor(this.mode === 'timer' ? Color.White : '#333333')
          .borderRadius(12)
          .shadow(this.mode === 'timer' ? {
            radius: 8,
            color: '#007DFF33',
            offsetY: 4
          } : null)
          .onClick(() => {
            this.switchMode('timer');
          })
      }
      .width('90%')
      .margin({ bottom: 20 })

      // 内容区域
      if (this.mode === 'stopwatch') {
        this.StopwatchContent();
      } else {
        this.TimerContent();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 秒表内容
  @Builder
  StopwatchContent() {
    Column() {
      // 大数字显示
      Column() {
        Text(this.formatStopwatchTime())
          .fontSize(64)
          .fontWeight(FontWeight.Bold)
          .fontFamily('monospace')
          .fontColor('#1A1A1A')
          .letterSpacing(4)
      }
      .width('100%')
      .padding({ top: 60, bottom: 60 })
      .justifyContent(FlexAlign.Center)

      // 控制按钮
      Row({ space: 24 }) {
        if (!this.stopwatchRunning && this.stopwatchTime === 0) {
          Button('开始')
            .width(140)
            .height(140)
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#34C759')
            .shadow({
              radius: 16,
              color: '#34C75933',
              offsetY: 8
            })
            .onClick(() => this.startStopwatch())
        } else if (this.stopwatchRunning) {
          Button('暂停')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#FF3B30')
            .shadow({
              radius: 12,
              color: '#FF3B3033',
              offsetY: 6
            })
            .onClick(() => this.pauseStopwatch())

          Button('计次')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#007DFF')
            .shadow({
              radius: 12,
              color: '#007DFF33',
              offsetY: 6
            })
            .onClick(() => this.recordLap())
        } else {
          Button('继续')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#34C759')
            .shadow({
              radius: 12,
              color: '#34C75933',
              offsetY: 6
            })
            .onClick(() => this.startStopwatch())

          Button('复位')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#8E8E93')
            .shadow({
              radius: 12,
              color: '#8E8E9333',
              offsetY: 6
            })
            .onClick(() => this.resetStopwatch())
        }
      }
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 40 })

      // 圈数列表
      if (this.laps.length > 0) {
        Column() {
          Text('计次记录')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#666666')
            .width('90%')
            .margin({ bottom: 12 })

          List({ space: 8 }) {
            ForEach(this.laps.slice().reverse(), (lap: LapRecord) => {
              ListItem() {
                Row() {
                  Text(`计次 ${lap.index}`)
                    .fontSize(16)
                    .fontColor('#333333')
                    .fontWeight(FontWeight.Medium)

                  Blank()

                  Text(this.formatMilliseconds(lap.lapTime))
                    .fontSize(15)
                    .fontColor('#666666')
                    .fontFamily('monospace')
                    .margin({ right: 20 })

                  Text(this.formatMilliseconds(lap.time))
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#007DFF')
                    .fontFamily('monospace')
                }
                .width('100%')
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .backgroundColor(Color.White)
                .borderRadius(12)
              }
            })
          }
          .width('90%')
          .layoutWeight(1)
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
  }

  // 倒计时内容
  @Builder
  TimerContent() {
    Column() {
      // 显示当前关联的任务(如果有)
      if (this.currentTask) {
        Row({ space: 12 }) {
          SymbolGlyph($r('sys.symbol.flag_fill'))
            .fontSize(24)
            .fontColor(['#007DFF'])

          Column({ space: 4 }) {
            Text('当前专注任务')
              .fontSize(12)
              .fontColor('#999999')
            
            Text(this.currentTask.name)
              .fontSize(16)
              .fontColor('#007DFF')
              .fontWeight(FontWeight.Medium)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('90%')
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .backgroundColor('#E8F4FF')
        .borderRadius(12)
        .margin({ top: 8, bottom: 16 })
      }

      // 预设快速计时
      if (!this.timerRunning && this.timerRemaining === 0) {
        Column({ space: 12 }) {
          Text('快速设置')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#666666')
            .margin({ top: 12 })

          Row({ space: 10 }) {
            ForEach(this.presets, (preset: number) => {
              Button(`${preset / 60}分钟`)
                .fontSize(15)
                .height(40)
                .layoutWeight(1)
                .type(ButtonType.Normal)
                .backgroundColor('#E8F4FF')
                .fontColor('#007DFF')
                .borderRadius(10)
                .onClick(() => this.setPresetTimer(preset))
            })
          }
          .width('90%')
        }
        .width('100%')
        .margin({ bottom: 20 })

        Divider()
          .width('85%')
          .color('#E5E5E5')
          .margin({ top: 16, bottom: 16 })
      }

      // 时间显示或设置
      if (this.timerRunning || this.timerRemaining > 0) {
        // 运行中显示倒计时
        Column() {
          Text(this.formatTimerTime())
            .fontSize(72)
            .fontWeight(FontWeight.Bold)
            .fontFamily('monospace')
            .fontColor(this.timerRemaining <= 60 && this.timerRunning ? '#FF3B30' : '#1A1A1A')
            .letterSpacing(6)
            .animation({
              duration: 300,
              curve: Curve.EaseInOut
            })
        }
        .width('100%')
        .padding({ top: 80, bottom: 80 })
        .justifyContent(FlexAlign.Center)
      } else {
        // 设置界面
        Row({ space: 8 }) {
          Column({ space: 8 }) {
            Text('时')
              .fontSize(14)
              .fontColor('#999999')
            TextInput({ text: this.timerHours.toString() })
              .width(70)
              .height(90)
              .fontSize(36)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .type(InputType.Number)
              .backgroundColor('#F8F8F8')
              .borderRadius(12)
              .onChange((value: string) => {
                this.timerHours = Math.max(0, Math.min(23, parseInt(value) || 0));
              })
          }

          Text(':')
            .fontSize(48)
            .fontColor('#CCCCCC')
            .margin({ top: 20 })

          Column({ space: 8 }) {
            Text('分')
              .fontSize(14)
              .fontColor('#999999')
            TextInput({ text: this.timerMinutes.toString() })
              .width(70)
              .height(90)
              .fontSize(36)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .type(InputType.Number)
              .backgroundColor('#F8F8F8')
              .borderRadius(12)
              .onChange((value: string) => {
                this.timerMinutes = Math.max(0, Math.min(59, parseInt(value) || 0));
              })
          }

          Text(':')
            .fontSize(48)
            .fontColor('#CCCCCC')
            .margin({ top: 20 })

          Column({ space: 8 }) {
            Text('秒')
              .fontSize(14)
              .fontColor('#999999')
            TextInput({ text: this.timerSeconds.toString() })
              .width(70)
              .height(90)
              .fontSize(36)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .type(InputType.Number)
              .backgroundColor('#F8F8F8')
              .borderRadius(12)
              .onChange((value: string) => {
                this.timerSeconds = Math.max(0, Math.min(59, parseInt(value) || 0));
              })
          }
        }
        .margin({ top: 60, bottom: 60 })
      }

      // 控制按钮
      Row({ space: 24 }) {
        if (!this.timerRunning && this.timerRemaining === 0) {
          Button('开始')
            .width(140)
            .height(140)
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#34C759')
            .enabled(this.timerHours + this.timerMinutes + this.timerSeconds > 0)
            .opacity(this.timerHours + this.timerMinutes + this.timerSeconds > 0 ? 1 : 0.4)
            .shadow({
              radius: 16,
              color: '#34C75933',
              offsetY: 8
            })
            .onClick(() => this.startTimer())
        } else if (this.timerRunning) {
          Button('暂停')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#FF9500')
            .shadow({
              radius: 12,
              color: '#FF950033',
              offsetY: 6
            })
            .onClick(() => this.pauseTimer())

          Button('取消')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#FF3B30')
            .shadow({
              radius: 12,
              color: '#FF3B3033',
              offsetY: 6
            })
            .onClick(() => this.cancelTimer())
        } else {
          Button('继续')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#34C759')
            .shadow({
              radius: 12,
              color: '#34C75933',
              offsetY: 6
            })
            .onClick(() => this.startTimer())

          Button('取消')
            .width(120)
            .height(120)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .type(ButtonType.Circle)
            .backgroundColor('#8E8E93')
            .shadow({
              radius: 12,
              color: '#8E8E9333',
              offsetY: 6
            })
            .onClick(() => this.cancelTimer())
        }
      }
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 20 })

      // 完成任务按钮(仅在有关联任务且计时器运行中时显示)
      if (this.currentTask && (this.timerRunning || this.timerRemaining > 0)) {
        Button('提前完成任务')
          .width('80%')
          .height(50)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .type(ButtonType.Normal)
          .backgroundColor('#34C759')
          .fontColor(Color.White)
          .borderRadius(25)
          .shadow({
            radius: 12,
            color: '#34C75933',
            offsetY: 6
          })
          .margin({ top: 24 })
          .onClick(() => this.completeTaskEarly())
      }
    }
    .width('100%')
    .height('100%')
  }

  // 秒表方法
  startStopwatch() {
    this.stopwatchRunning = true;
    const startTime = Date.now() - this.stopwatchTime;
    this.stopwatchInterval = setInterval(() => {
      this.stopwatchTime = Date.now() - startTime;
    }, 10);
  }

  pauseStopwatch() {
    this.stopwatchRunning = false;
    clearInterval(this.stopwatchInterval);
  }

  resetStopwatch() {
    this.stopwatchTime = 0;
    this.laps = [];
  }

  recordLap() {
    const lastLapTime = this.laps.length > 0 ? this.laps[this.laps.length - 1].time : 0;
    this.laps.push({
      index: this.laps.length + 1,
      time: this.stopwatchTime,
      lapTime: this.stopwatchTime - lastLapTime
    });
  }

  // 计时器方法
  startTimer() {
    if (this.timerRemaining === 0) {
      this.timerRemaining = this.timerHours * 3600 + this.timerMinutes * 60 + this.timerSeconds;
      this.timerStartTime = Date.now(); // 记录开始时间
    }
    this.timerRunning = true;
    this.timerInterval = setInterval(() => {
      this.timerRemaining--;
      if (this.timerRemaining <= 0) {
        this.timerComplete();
      }
    }, 1000);
  }

  pauseTimer() {
    this.timerRunning = false;
    clearInterval(this.timerInterval);
  }

  cancelTimer() {
    this.timerRunning = false;
    const actualUsedTime = Math.floor((Date.now() - this.timerStartTime) / 1000);
    this.timerRemaining = 0;
    clearInterval(this.timerInterval);
    // 如果有关联任务,标记任务完成
    if (AppState.currentTask) {
      const task = AppState.currentTask;
      task.actualTime = actualUsedTime > 0 ? actualUsedTime : task.estimatedTime - this.timerRemaining;
      task.completedTime = Date.now();
      task.status = 'completed';
      // 移动到历史记录
      AppState.completedTasks.push(task);
      AppState.tasks = AppState.tasks.filter(t => t.id !== task.id);
      AppState.currentTask = null;
      this.currentTask = null; // 清除响应式状态
      
      // 先保存数据
      AppState.saveAllData();
      // 再通知UI更新
      this.onTaskComplete();
    }
  }

  timerComplete() {
    this.timerRunning = false;
    this.timerRemaining = 0;
    const actualUsedTime = Math.floor((Date.now() - this.timerStartTime) / 1000);
    clearInterval(this.timerInterval);
    // 播放提示音或振动
    // 完成任务
    if (AppState.currentTask) {
      const task = AppState.currentTask;
      task.actualTime = actualUsedTime;
      task.completedTime = Date.now();
      task.status = 'completed';
      AppState.completedTasks.push(task);
      AppState.tasks = AppState.tasks.filter(t => t.id !== task.id);
      AppState.currentTask = null;
      this.currentTask = null; // 清除响应式状态
      
      // 先保存数据
      AppState.saveAllData();
      // 再通知UI更新
      this.onTaskComplete();
    }
  }

  completeTaskEarly() {
    // 提前完成任务
    this.timerRunning = false;
    const actualUsedTime = Math.floor((Date.now() - this.timerStartTime) / 1000);
    clearInterval(this.timerInterval);
    
    if (this.currentTask) {
      const task = this.currentTask;
      task.actualTime = actualUsedTime > 0 ? actualUsedTime : 0;
      task.completedTime = Date.now();
      task.status = 'completed';
      AppState.completedTasks.push(task);
      AppState.tasks = AppState.tasks.filter(t => t.id !== task.id);
      AppState.currentTask = null;
      this.currentTask = null;
      
      // 先保存数据
      AppState.saveAllData();
      // 再通知UI更新
      this.onTaskComplete();
    }
    
    // 重置计时器
    this.timerRemaining = 0;
    this.timerHours = 0;
    this.timerMinutes = 0;
    this.timerSeconds = 0;
  }

  setPresetTimer(seconds: number) {
    this.timerHours = Math.floor(seconds / 3600);
    this.timerMinutes = Math.floor((seconds % 3600) / 60);
    this.timerSeconds = seconds % 60;
  }

  switchMode(mode: 'stopwatch' | 'timer') {
    // 切换前停止当前计时
    if (this.mode === 'stopwatch') {
      this.pauseStopwatch();
    } else {
      this.pauseTimer();
    }
    this.mode = mode;
  }

  // 格式化方法
  formatStopwatchTime(): string {
    const totalSeconds = Math.floor(this.stopwatchTime / 1000);
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;
    const milliseconds = Math.floor((this.stopwatchTime % 1000) / 10);
    return `${this.pad(minutes)}:${this.pad(seconds)}.${this.pad(milliseconds)}`;
  }

  formatTimerTime(): string {
    const hours = Math.floor(this.timerRemaining / 3600);
    const minutes = Math.floor((this.timerRemaining % 3600) / 60);
    const seconds = this.timerRemaining % 60;
    if (hours > 0) {
      return `${this.pad(hours)}:${this.pad(minutes)}:${this.pad(seconds)}`;
    }
    return `${this.pad(minutes)}:${this.pad(seconds)}`;
  }

  formatMilliseconds(ms: number): string {
    const totalSeconds = Math.floor(ms / 1000);
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;
    const milliseconds = Math.floor((ms % 1000) / 10);
    return `${this.pad(minutes)}:${this.pad(seconds)}.${this.pad(milliseconds)}`;
  }

  pad(num: number): string {
    return num.toString().padStart(2, '0');
  }

  aboutToDisappear() {
    clearInterval(this.stopwatchInterval);
    clearInterval(this.timerInterval);
  }
}
