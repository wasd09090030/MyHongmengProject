/**
 * UserModel - 用户数据模型
 * 负责用户认证和数据持久化
 */

import preferences from '@ohos.data.preferences';

// 用户信息接口
export interface UserInfo {
  username: string;
  password: string;
  createdAt: number;
  lastLoginAt: number;
}

// 操作结果接口
export interface OperationResult {
  success: boolean;
  message: string;
}

// 用户管理类
export class UserManager {
  private static preferencesInstance: preferences.Preferences | null = null;
  private static readonly PREFERENCE_NAME: string = 'user_data';
  private static readonly KEY_USERS: string = 'users';
  private static readonly KEY_CURRENT_USER: string = 'current_user';

  // 初始化 Preferences
  static async init(context: Context): Promise<void> {
    if (!UserManager.preferencesInstance) {
      UserManager.preferencesInstance = await preferences.getPreferences(context, UserManager.PREFERENCE_NAME);
    }
  }

  // 注册新用户
  static async register(username: string, password: string): Promise<OperationResult> {
    if (!username || !password) {
      const result: OperationResult = { success: false, message: '用户名和密码不能为空' };
      return result;
    }

    if (username.length < 3) {
      const result: OperationResult = { success: false, message: '用户名至少3个字符' };
      return result;
    }

    if (password.length < 6) {
      const result: OperationResult = { success: false, message: '密码至少6个字符' };
      return result;
    }

    try {
      const users = await UserManager.getAllUsers();
      
      // 检查用户名是否已存在
      if (users[username]) {
        const result: OperationResult = { success: false, message: '用户名已存在' };
        return result;
      }

      // 创建新用户
      const newUser: UserInfo = {
        username,
        password,
        createdAt: Date.now(),
        lastLoginAt: Date.now()
      };

      users[username] = newUser;
      await UserManager.saveUsers(users);
      await UserManager.setCurrentUser(username);

      const result: OperationResult = { success: true, message: '注册成功' };
      return result;
    } catch (error) {
      console.error('Register error:', error);
      const result: OperationResult = { success: false, message: '注册失败，请重试' };
      return result;
    }
  }

  // 用户登录
  static async login(username: string, password: string): Promise<OperationResult> {
    if (!username || !password) {
      const result: OperationResult = { success: false, message: '用户名和密码不能为空' };
      return result;
    }

    try {
      const users = await UserManager.getAllUsers();
      const user = users[username];

      if (!user) {
        const result: OperationResult = { success: false, message: '用户不存在' };
        return result;
      }

      if (user.password !== password) {
        const result: OperationResult = { success: false, message: '密码错误' };
        return result;
      }

      // 更新最后登录时间
      user.lastLoginAt = Date.now();
      users[username] = user;
      await UserManager.saveUsers(users);
      await UserManager.setCurrentUser(username);

      const result: OperationResult = { success: true, message: '登录成功' };
      return result;
    } catch (error) {
      console.error('Login error:', error);
      const result: OperationResult = { success: false, message: '登录失败，请重试' };
      return result;
    }
  }

  // 获取所有用户
  private static async getAllUsers(): Promise<Record<string, UserInfo>> {
    if (!UserManager.preferencesInstance) {
      const emptyUsers: Record<string, UserInfo> = {};
      return emptyUsers;
    }

    try {
      const usersJson = await UserManager.preferencesInstance.get(UserManager.KEY_USERS, '{}');
      const users: Record<string, UserInfo> = JSON.parse(usersJson as string) as Record<string, UserInfo>;
      return users;
    } catch (error) {
      console.error('Get users error:', error);
      const emptyUsers: Record<string, UserInfo> = {};
      return emptyUsers;
    }
  }

  // 保存用户数据
  private static async saveUsers(users: Record<string, UserInfo>): Promise<void> {
    if (!UserManager.preferencesInstance) {
      return;
    }

    try {
      await UserManager.preferencesInstance.put(UserManager.KEY_USERS, JSON.stringify(users));
      await UserManager.preferencesInstance.flush();
    } catch (error) {
      console.error('Save users error:', error);
    }
  }

  // 设置当前登录用户
  private static async setCurrentUser(username: string): Promise<void> {
    if (!UserManager.preferencesInstance) {
      return;
    }

    try {
      await UserManager.preferencesInstance.put(UserManager.KEY_CURRENT_USER, username);
      await UserManager.preferencesInstance.flush();
    } catch (error) {
      console.error('Set current user error:', error);
    }
  }

  // 获取当前登录用户
  static async getCurrentUser(): Promise<string | null> {
    if (!UserManager.preferencesInstance) {
      return null;
    }

    try {
      const username = await UserManager.preferencesInstance.get(UserManager.KEY_CURRENT_USER, '');
      return username ? username as string : null;
    } catch (error) {
      console.error('Get current user error:', error);
      return null;
    }
  }

  // 退出登录
  static async logout(): Promise<void> {
    if (!UserManager.preferencesInstance) {
      return;
    }

    try {
      await UserManager.preferencesInstance.delete(UserManager.KEY_CURRENT_USER);
      await UserManager.preferencesInstance.flush();
    } catch (error) {
      console.error('Logout error:', error);
    }
  }

  // 检查是否已登录
  static async isLoggedIn(): Promise<boolean> {
    const currentUser = await UserManager.getCurrentUser();
    return currentUser !== null && currentUser !== '';
  }
}
