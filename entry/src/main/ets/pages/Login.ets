/**
 * Login Page - 独立登录入口
 */

import { LoginPage } from '../components/LoginPage';
import { UserManager } from '../models/UserModel';
import { common } from '@kit.AbilityKit';
import router from '@ohos.router';

@Entry
@Component
struct Login {
  @State isReady: boolean = false;

  aboutToAppear() {
    this.prepareLogin();
  }

  async prepareLogin() {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await UserManager.init(context);
      const loggedIn = await UserManager.isLoggedIn();
      if (loggedIn) {
        router.replaceUrl({ url: 'pages/Index' });
        return;
      }
      this.isReady = true;
    } catch (err) {
      console.error('Login page init error:', JSON.stringify(err));
      this.isReady = true;
    }
  }

  build() {
    if (!this.isReady) {
      Column() {
        LoadingProgress()
          .width(40)
          .height(40)
          .color('#007DFF')
        Text('加载中...')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 12 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F5F5F5')
    } else {
      LoginPage({ onLoginSuccess: () => { this.handleLoginSuccess(); } });
    }
  }

  async handleLoginSuccess() {
    router.replaceUrl({ url: 'pages/Index' });
  }
}
