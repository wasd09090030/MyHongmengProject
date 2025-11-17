/**
 * LoginPage - 登录注册页面
 */

import { UserManager, OperationResult } from '../models/UserModel';

interface GeneratedTypeLiteralInterface_1 {
  success: boolean;
  message: string;
}

@Component
export struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @State isLogin: boolean = true; // true: 登录模式, false: 注册模式
  @State errorMessage: string = '';
  @State isLoading: boolean = false;
  
  // 登录成功回调
  onLoginSuccess: () => void = () => {};

  build() {
    Column() {
      // 顶部装饰
      Column() {
        SymbolGlyph($r('sys.symbol.clock_fill'))
          .fontSize(80)
          .fontColor(['#007DFF'])
          .margin({ top: 80, bottom: 20 })
        
        Text('专注时间')
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .margin({ bottom: 8 })
        
        Text('高效管理你的每一分钟')
          .fontSize(16)
          .fontColor('#666666')
      }
      .width('100%')
      .margin({ bottom: 60 })

      // 登录/注册表单
      Column({ space: 20 }) {
        // 用户名输入
        Column({ space: 8 }) {
          Text('用户名')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)
          
          TextInput({ placeholder: '请输入用户名(至少3个字符)' })
            .width('100%')
            .height(50)
            .fontSize(16)
            .backgroundColor('#F8F8F8')
            .borderRadius(12)
            .onChange((value: string) => {
              this.username = value;
              this.errorMessage = '';
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // 密码输入
        Column({ space: 8 }) {
          Text('密码')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)
          
          TextInput({ placeholder: '请输入密码(至少6个字符)' })
            .width('100%')
            .height(50)
            .fontSize(16)
            .type(InputType.Password)
            .backgroundColor('#F8F8F8')
            .borderRadius(12)
            .onChange((value: string) => {
              this.password = value;
              this.errorMessage = '';
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // 错误提示
        if (this.errorMessage) {
          Row({ space: 8 }) {
            SymbolGlyph($r('sys.symbol.exclamationmark_circle_fill'))
              .fontSize(16)
              .fontColor(['#FF3B30'])
            
            Text(this.errorMessage)
              .fontSize(14)
              .fontColor('#FF3B30')
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor('#FFF1F0')
          .borderRadius(8)
        }

        // 登录/注册按钮
        Button(this.isLogin ? '登录' : '注册')
          .width('100%')
          .height(50)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .type(ButtonType.Normal)
          .backgroundColor('#007DFF')
          .borderRadius(12)
          .enabled(!this.isLoading)
          .opacity(this.isLoading ? 0.6 : 1)
          .shadow({
            radius: 12,
            color: '#007DFF33',
            offsetY: 6
          })
          .onClick(() => {
            this.handleSubmit();
          })

        // 切换登录/注册模式
        Row({ space: 4 }) {
          Text(this.isLogin ? '还没有账号？' : '已有账号？')
            .fontSize(14)
            .fontColor('#666666')
          
          Text(this.isLogin ? '立即注册' : '去登录')
            .fontSize(14)
            .fontColor('#007DFF')
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              this.isLogin = !this.isLogin;
              this.errorMessage = '';
            })
        }
        .margin({ top: 12 })
      }
      .width('85%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .shadow({
        radius: 20,
        color: '#10000000',
        offsetY: 8
      })

      Blank()

      // 底部提示
      Text('专注工作，高效生活')
        .fontSize(12)
        .fontColor('#999999')
        .margin({ bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 处理提交
  async handleSubmit() {
    if (this.isLoading) {
      return;
    }

    // 验证输入
    if (!this.username.trim()) {
      this.errorMessage = '请输入用户名';
      return;
    }

    if (!this.password.trim()) {
      this.errorMessage = '请输入密码';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      let result: OperationResult;
      if (this.isLogin) {
        // 登录
        result = await UserManager.login(this.username.trim(), this.password);
      } else {
        // 注册
        result = await UserManager.register(this.username.trim(), this.password);
      }

      if (result.success) {
        // 登录/注册成功
        this.onLoginSuccess();
      } else {
        // 显示错误信息
        this.errorMessage = result.message;
      }
    } catch (error) {
      console.error('Submit error:', error);
      this.errorMessage = '操作失败，请重试';
    } finally {
      this.isLoading = false;
    }
  }
}
