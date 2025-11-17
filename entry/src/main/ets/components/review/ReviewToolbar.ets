/**
 * ReviewToolbar - 回顾页面工具栏组件
 * 包含刷新按钮、测试按钮等工具
 */

import { TaskItem, AppState, DataStorage } from '../../models/TaskModel';

/**
 * 工具栏组件
 */
@Builder
export function ReviewToolbar(
  onRefresh: () => void,
  onTestTask: () => void
) {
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
      onTestTask();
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
    .onClick(() => {
      onRefresh();
    })
  }
  .width('100%')
}

/**
 * 筛选按钮
 */
@Builder
export function FilterChip(
  label: string,
  mode: 'all' | 'week' | 'month',
  currentMode: 'all' | 'week' | 'month',
  onModeChange: (mode: 'all' | 'week' | 'month') => void
) {
  Button(label)
    .fontSize(14)
    .height(36)
    .padding({ left: 20, right: 20 })
    .backgroundColor(currentMode === mode ? '#007DFF' : '#F1F3F5')
    .fontColor(currentMode === mode ? Color.White : '#666666')
    .borderRadius(18)
    .onClick(() => {
      onModeChange(mode);
    })
}
