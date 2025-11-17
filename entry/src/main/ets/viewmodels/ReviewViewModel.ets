/**
 * ReviewViewModel - 回顾页面视图模型
 * 负责统计数据的计算和业务逻辑
 */

import { TaskItem, AppState } from '../models/TaskModel';

// 时间分布数据接口
export interface TimeDistributionItem {
  label: string;
  hours: number;
  color: string;
}

export class ReviewViewModel {
  /**
   * 计算总时长(小时)
   */
  static calculateTotalTime(): string {
    const totalSeconds = AppState.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    const result = (totalSeconds / 3600).toFixed(1);
    console.info('calculateTotalTime: totalSeconds=' + totalSeconds + ', result=' + result);
    return result;
  }

  /**
   * 计算平均时长(分钟)
   */
  static calculateAverageTime(): string {
    if (AppState.completedTasks.length === 0) return '0';
    const totalSeconds = AppState.completedTasks.reduce((sum, task) =>
      sum + (task.actualTime || 0), 0);
    const result = Math.floor(totalSeconds / AppState.completedTasks.length / 60).toString();
    console.info('calculateAverageTime: totalSeconds=' + totalSeconds + ', count=' + AppState.completedTasks.length + ', result=' + result);
    return result;
  }

  /**
   * 计算效率指数(百分比)
   */
  static calculateEfficiencyRate(): string {
    if (AppState.completedTasks.length === 0) return '0';
    let totalEfficiency = 0;
    AppState.completedTasks.forEach(task => {
      if (task.actualTime && task.actualTime > 0) {
        totalEfficiency += (task.estimatedTime / task.actualTime) * 100;
      }
    });
    return (totalEfficiency / AppState.completedTasks.length).toFixed(0);
  }

  /**
   * 获取激励文案
   */
  static getMotivationalText(completedCount: number): string {
    if (completedCount === 0) return '开始你的专注之旅';
    if (completedCount < 5) return '很好的开始,继续保持!';
    if (completedCount < 10) return '专注力正在养成中';
    if (completedCount < 20) return '你已经是时间管理高手了!';
    return '坚持让你成为更好的自己';
  }

  /**
   * 获取时间分布数据
   */
  static getTimeDistribution(completedTasks: TaskItem[]): TimeDistributionItem[] {
    const distribution: TimeDistributionItem[] = [
      { label: '今天', hours: 0, color: '#007DFF' },
      { label: '昨天', hours: 0, color: '#5AC8FA' },
      { label: '本周', hours: 0, color: '#34C759' },
      { label: '本月', hours: 0, color: '#FF9500' }
    ];

    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    completedTasks.forEach(task => {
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

  /**
   * 获取时间分布的最大值(用于图表缩放)
   */
  static getMaxHours(distribution: TimeDistributionItem[]): number {
    return Math.max(...distribution.map(d => d.hours), 1);
  }

  /**
   * 获取超预期完成的任务数量
   */
  static getAheadCount(completedTasks: TaskItem[]): number {
    return completedTasks.filter(t => {
      if (!t.actualTime) return false;
      return t.estimatedTime / t.actualTime > 1.1;
    }).length;
  }

  /**
   * 获取准时完成的任务数量
   */
  static getOnTimeCount(completedTasks: TaskItem[]): number {
    return completedTasks.filter(t => {
      if (!t.actualTime) return false;
      const ratio = t.estimatedTime / t.actualTime;
      return ratio >= 0.9 && ratio <= 1.1;
    }).length;
  }

  /**
   * 获取延时完成的任务数量
   */
  static getDelayedCount(completedTasks: TaskItem[]): number {
    return completedTasks.filter(t => {
      if (!t.actualTime) return false;
      return t.estimatedTime / t.actualTime < 0.9;
    }).length;
  }

  /**
   * 获取效率标签
   */
  static getEfficiencyLabel(task: TaskItem): string {
    if (!task.actualTime) return '未知';
    const ratio = task.estimatedTime / task.actualTime;
    if (ratio >= 0.9 && ratio <= 1.1) return '准时';
    if (ratio < 0.9) return '延时';
    return '提前';
  }

  /**
   * 获取效率颜色
   */
  static getEfficiencyColor(task: TaskItem): ResourceColor {
    if (!task.actualTime) return '#999999';
    const ratio = task.estimatedTime / task.actualTime;
    if (ratio >= 0.9 && ratio <= 1.1) return '#34C759'; // 绿色:高效
    if (ratio < 0.9) return '#FF9500'; // 橙色:超时
    return '#007DFF'; // 蓝色:提前完成
  }

  /**
   * 根据筛选模式获取过滤后的任务
   */
  static getFilteredTasks(completedTasks: TaskItem[], filterMode: 'all' | 'week' | 'month'): TaskItem[] {
    const now = Date.now();
    const dayMs = 24 * 60 * 60 * 1000;

    switch (filterMode) {
      case 'week':
        return completedTasks.filter(t => now - (t.completedTime || 0) <= 7 * dayMs);
      case 'month':
        return completedTasks.filter(t => now - (t.completedTime || 0) <= 30 * dayMs);
      default:
        return completedTasks;
    }
  }

  /**
   * 格式化日期时间
   */
  static formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    return `${month}-${day} ${hours}:${minutes}`;
  }
}
