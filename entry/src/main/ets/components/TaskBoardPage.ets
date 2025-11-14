import { TaskItem, AppState } from '../models/TaskModel';

// ==================== P2: 任务板页面 ====================
@Component
export struct TaskBoardPage {
  @State tasks: TaskItem[] = AppState.tasks;
  @State showAddDialog: boolean = false;
  @State newTaskName: string = '';
  @State newTaskMinutes: number = 25;
  onSwitchToTimer: (task: TaskItem) => void = () => {}; // 接收回调函数作为普通参数
  
  // 监听任务更新信号
  @Consume('taskUpdateSignal') @Watch('onTaskUpdate') taskUpdateSignal: number;

  // 任务更新时刷新列表
  onTaskUpdate() {
    this.tasks = AppState.tasks.slice(); // 创建新数组触发更新
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('专注任务')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)

        Blank()

        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.plus'))
            .fontSize(24)
            .fontColor([Color.White])
        }
        .width(40)
        .height(40)
        .backgroundColor('#007DFF')
        .onClick(() => {
          this.showAddDialog = true;
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 10 })

      // 任务列表
      if (this.tasks.length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.doc_plaintext'))
            .fontSize(80)
            .fontColor(['#CCCCCC'])

          Text('暂无任务')
            .fontSize(18)
            .fontColor('#999999')
            .margin({ top: 20 })

          Text('点击右上角 + 添加新任务')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.tasks, (task: TaskItem) => {
            ListItem() {
              this.TaskCard(task);
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 20, right: 20, top: 10 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .bindContentCover($$this.showAddDialog, this.AddTaskDialog(), {
      modalTransition: ModalTransition.DEFAULT
    })
  }

  @Builder
  TaskCard(task: TaskItem) {
    Column() {
      Row() {
        Text(task.name)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.trash'))
            .fontSize(20)
            .fontColor(['#FF3B30'])
        }
        .width(32)
        .height(32)
        .backgroundColor('#FFF1F0')
        .onClick(() => {
          this.deleteTask(task.id);
        })
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        SymbolGlyph($r('sys.symbol.clock'))
          .fontSize(16)
          .fontColor(['#666666'])

        Text(`预估时长: ${Math.floor(task.estimatedTime / 60)} 分钟`)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ left: 6 })

        Blank()

        Button('开始专注')
          .fontSize(14)
          .height(36)
          .type(ButtonType.Capsule)
          .backgroundColor('#34C759')
          .onClick(() => {
            this.startFocus(task);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#10000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  AddTaskDialog() {
    Column() {
      Text('添加新任务')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 24 })

      TextInput({ placeholder: '任务名称' })
        .width('100%')
        .onChange((value: string) => {
          this.newTaskName = value;
        })
        .margin({ bottom: 20 })

      Row() {
        Text('预估时长:')
          .fontSize(16)

        Blank()

        Button('-')
          .width(40)
          .height(40)
          .onClick(() => {
            if (this.newTaskMinutes > 5) {
              this.newTaskMinutes -= 5;
            }
          })

        Text(`${this.newTaskMinutes} 分钟`)
          .fontSize(16)
          .width(100)
          .textAlign(TextAlign.Center)

        Button('+')
          .width(40)
          .height(40)
          .onClick(() => {
            this.newTaskMinutes += 5;
          })
      }
      .width('100%')
      .margin({ bottom: 30 })

      Row() {
        Button('取消')
          .width('45%')
          .backgroundColor('#F1F3F5')
          .fontColor(Color.Black)
          .onClick(() => {
            this.showAddDialog = false;
            this.resetDialog();
          })

        Button('添加')
          .width('45%')
          .backgroundColor('#007DFF')
          .onClick(() => {
            this.addTask();
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('85%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  addTask() {
    if (this.newTaskName.trim() === '') {
      return;
    }
    const newTask: TaskItem = {
      id: Date.now().toString(),
      name: this.newTaskName,
      estimatedTime: this.newTaskMinutes * 60,
      status: 'pending'
    };
    AppState.tasks.push(newTask);
    this.tasks = AppState.tasks;
    this.showAddDialog = false;
    this.resetDialog();
    // 保存数据
    AppState.saveAllData();
  }

  deleteTask(id: string) {
    AppState.tasks = AppState.tasks.filter(t => t.id !== id);
    this.tasks = AppState.tasks;
    // 保存数据
    AppState.saveAllData();
  }

  startFocus(task: TaskItem) {
    // 使用回调函数切换到计时器页面
    this.onSwitchToTimer(task);
  }

  resetDialog() {
    this.newTaskName = '';
    this.newTaskMinutes = 25;
  }
}
