// 任务数据模型
export interface TaskItem {
  id: string;
  name: string;
  estimatedTime: number; // 预估时长(秒)
  actualTime?: number; // 实际用时(秒)
  completedTime?: number; // 完成时间戳
  status: 'pending' | 'completed';
}

// 圈数记录模型
export interface LapRecord {
  index: number;
  time: number;
  lapTime: number;
}

// 全局状态管理类
export class AppState {
  // P2 任务列表
  static tasks: TaskItem[] = [
    // 示例数据,可注释掉
    {
      id: '1',
      name: '完成ArkTS课程作业',
      estimatedTime: 25 * 60,
      status: 'pending'
    },
    {
      id: '2',
      name: '阅读技术文档30分钟',
      estimatedTime: 30 * 60,
      status: 'pending'
    }
  ];
  
  // P3 历史记录
  static completedTasks: TaskItem[] = [
    // 示例数据,可注释掉
    {
      id: 'c1',
      name: '早晨运动',
      estimatedTime: 20 * 60,
      actualTime: 22 * 60,
      completedTime: Date.now() - 2 * 60 * 60 * 1000,
      status: 'completed'
    },
    {
      id: 'c2',
      name: '学习新技术',
      estimatedTime: 45 * 60,
      actualTime: 40 * 60,
      completedTime: Date.now() - 5 * 60 * 60 * 1000,
      status: 'completed'
    }
  ];
  
  // P1 -> P2 联动数据
  static currentTask: TaskItem | null = null;
  static activeTimerValue: number = 0; // 当前正在运行的计时器值
}
