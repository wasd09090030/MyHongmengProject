import { preferences } from '@kit.ArkData';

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

// 数据持久化管理类
export class DataStorage {
  private static prefsInstance: preferences.Preferences | null = null;
  private static readonly PREFS_NAME = 'TaskManagerPrefs';
  private static readonly KEY_TASKS = 'tasks';
  private static readonly KEY_COMPLETED_TASKS = 'completedTasks';

  // 初始化 Preferences
  static async init(context: Context): Promise<void> {
    try {
      DataStorage.prefsInstance = await preferences.getPreferences(context, DataStorage.PREFS_NAME);
      console.info('DataStorage initialized successfully');
    } catch (err) {
      console.error('Failed to init DataStorage: ' + JSON.stringify(err));
    }
  }

  // 保存待办任务
  static async saveTasks(tasks: TaskItem[]): Promise<void> {
    if (!DataStorage.prefsInstance) {
      console.error('Preferences not initialized');
      return;
    }
    try {
      await DataStorage.prefsInstance.put(DataStorage.KEY_TASKS, JSON.stringify(tasks));
      await DataStorage.prefsInstance.flush();
      console.info('Tasks saved successfully');
    } catch (err) {
      console.error('Failed to save tasks: ' + JSON.stringify(err));
    }
  }

  // 加载待办任务
  static async loadTasks(): Promise<TaskItem[]> {
    if (!DataStorage.prefsInstance) {
      console.error('Preferences not initialized');
      return [];
    }
    try {
      const tasksStr = await DataStorage.prefsInstance.get(DataStorage.KEY_TASKS, '[]') as string;
      const tasks = JSON.parse(tasksStr) as TaskItem[];
      console.info('Tasks loaded successfully: ' + tasks.length + ' items');
      return tasks;
    } catch (err) {
      console.error('Failed to load tasks: ' + JSON.stringify(err));
      return [];
    }
  }

  // 保存已完成任务
  static async saveCompletedTasks(tasks: TaskItem[]): Promise<void> {
    if (!DataStorage.prefsInstance) {
      console.error('Preferences not initialized');
      return;
    }
    try {
      await DataStorage.prefsInstance.put(DataStorage.KEY_COMPLETED_TASKS, JSON.stringify(tasks));
      await DataStorage.prefsInstance.flush();
      console.info('Completed tasks saved successfully');
    } catch (err) {
      console.error('Failed to save completed tasks: ' + JSON.stringify(err));
    }
  }

  // 加载已完成任务
  static async loadCompletedTasks(): Promise<TaskItem[]> {
    if (!DataStorage.prefsInstance) {
      console.error('Preferences not initialized');
      return [];
    }
    try {
      const tasksStr = await DataStorage.prefsInstance.get(DataStorage.KEY_COMPLETED_TASKS, '[]') as string;
      const tasks = JSON.parse(tasksStr) as TaskItem[];
      console.info('Completed tasks loaded successfully: ' + tasks.length + ' items');
      return tasks;
    } catch (err) {
      console.error('Failed to load completed tasks: ' + JSON.stringify(err));
      return [];
    }
  }

  // 清除所有数据
  static async clearAll(): Promise<void> {
    if (!DataStorage.prefsInstance) {
      console.error('Preferences not initialized');
      return;
    }
    try {
      await DataStorage.prefsInstance.clear();
      await DataStorage.prefsInstance.flush();
      console.info('All data cleared successfully');
    } catch (err) {
      console.error('Failed to clear data: ' + JSON.stringify(err));
    }
  }
}

// 全局状态管理类
export class AppState {
  // P2 任务列表
  static tasks: TaskItem[] = [];
  
  // P3 历史记录
  static completedTasks: TaskItem[] = [];
  
  // P1 -> P2 联动数据
  static currentTask: TaskItem | null = null;
  static activeTimerValue: number = 0; // 当前正在运行的计时器值

  // 初始化数据(从持久化存储加载)
  static async loadData(context: Context): Promise<void> {
    await DataStorage.init(context);
    AppState.tasks = await DataStorage.loadTasks();
    AppState.completedTasks = await DataStorage.loadCompletedTasks();
    
    // 如果没有数据,使用示例数据
    if (AppState.tasks.length === 0) {
      AppState.tasks = [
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
      await DataStorage.saveTasks(AppState.tasks);
    }
    
    if (AppState.completedTasks.length === 0) {
      AppState.completedTasks = [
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
      await DataStorage.saveCompletedTasks(AppState.completedTasks);
    }
  }

  // 保存所有数据
  static async saveAllData(): Promise<void> {
    await DataStorage.saveTasks(AppState.tasks);
    await DataStorage.saveCompletedTasks(AppState.completedTasks);
  }
}
