/**
 * ReviewCardComponents - 回顾页面卡片组件
 * 包含各种统计卡片的UI组件
 */

import { TaskItem } from '../../models/TaskModel';
import { TimeDistributionItem, ReviewViewModel } from '../../viewmodels/ReviewViewModel';

/**
 * 主统计卡片 - 英雄卡片
 */
@Builder
export function HeroStatCard(
  totalTime: string,
  completedCount: number,
  averageTime: string,
  efficiencyRate: string,
  forceRefresh: number
) {
  Column() {
    Row() {
      Column({ space: 8 }) {
        Text('累计专注时长')
          .fontSize(14)
          .fontColor('#FFFFFF99')
        
        Row({ space: 4 }) {
          Text(totalTime)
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
          Text(completedCount.toString())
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
          Text(averageTime)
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
          Text(efficiencyRate)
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
  .opacity(forceRefresh >= 0 ? 1 : 0)
}

/**
 * 时间分布图表卡片
 */
@Builder
export function TimeDistributionChart(distribution: TimeDistributionItem[], maxHours: number) {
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
      ForEach(distribution, (item: TimeDistributionItem) => {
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
              .width(`${Math.min(item.hours / maxHours * 100, 100)}%`)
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

/**
 * 效率分析卡片
 */
@Builder
export function EfficiencyTrendCard(
  aheadCount: number,
  onTimeCount: number,
  delayedCount: number
) {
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
        Text(aheadCount.toString())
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
        Text(onTimeCount.toString())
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
        Text(delayedCount.toString())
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

/**
 * 成就徽章墙
 */
@Builder
export function AchievementBadges(
  completedCount: number,
  onTimeCount: number
) {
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
        BadgeItem('首次专注', 'flame_fill', completedCount >= 1, '#FF6B6B')
      }
      GridItem() {
        BadgeItem('连续7天', 'calendar_badge_clock', false, '#4ECDC4')
      }
      GridItem() {
        BadgeItem('时间大师', 'clock_fill', completedCount >= 10, '#FFD700')
      }
      GridItem() {
        BadgeItem('效率之王', 'bolt_fill', onTimeCount >= 5, '#007DFF')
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

/**
 * 单个徽章项
 */
@Builder
function BadgeItem(title: string, icon: string, unlocked: boolean, color: string) {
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

/**
 * 增强版历史卡片
 */
@Builder
export function EnhancedHistoryCard(task: TaskItem, index: number, totalCount: number) {
  Row({ space: 16 }) {
    Column({ space: 4 }) {
      SymbolGlyph($r('sys.symbol.checkmark_circle_fill'))
        .fontSize(32)
        .fontColor([ReviewViewModel.getEfficiencyColor(task)])
      
      Text(`#${totalCount - index}`)
        .fontSize(12)
        .fontColor('#999999')
    }

    Column({ space: 12 }) {
      Row() {
        Text(task.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        
        Text(ReviewViewModel.formatDate(task.completedTime!))
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')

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
            .fontColor([ReviewViewModel.getEfficiencyColor(task)])
          Text(`${Math.floor((task.actualTime || 0) / 60)}分`)
            .fontSize(13)
            .fontColor(ReviewViewModel.getEfficiencyColor(task))
            .fontWeight(FontWeight.Medium)
        }

        Blank()

        Text(ReviewViewModel.getEfficiencyLabel(task))
          .fontSize(11)
          .fontColor(Color.White)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(ReviewViewModel.getEfficiencyColor(task))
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
