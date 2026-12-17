import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit'
import { webview } from '@kit.ArkWeb'

const DOMAIN = 0x4F50 // 'OP'

export default class EntryAbility extends UIAbility {
  onCreate(_want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
    } catch (err) {
      hilog.error(DOMAIN, 'OpenPencil', 'setColorMode failed: %{public}s', JSON.stringify(err))
    }
    // Warm ArkWeb before the first page so a scheme handler can catch the entry request.
    try {
      webview.WebviewController.initializeWebEngine()
    } catch (err) {
      hilog.error(DOMAIN, 'OpenPencil', 'initializeWebEngine failed: %{public}s', JSON.stringify(err))
    }
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onCreate')
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onDestroy')
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onWindowStageCreate')

    windowStage.getMainWindow((err: BusinessError, win: window.Window) => {
      if (err.code) {
        hilog.error(DOMAIN, 'OpenPencil', 'getMainWindow failed: %{public}s', JSON.stringify(err))
        return
      }
      win.setWindowLayoutFullScreen(true).catch((error: BusinessError) => {
        hilog.error(DOMAIN, 'OpenPencil', 'full screen failed: %{public}s', JSON.stringify(error))
      })
      win.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: '#F5F5EF',
        navigationBarContentColor: '#F5F5EF'
      }).catch((error: BusinessError) => {
        hilog.error(DOMAIN, 'OpenPencil', 'system bar failed: %{public}s', JSON.stringify(error))
      })
    })

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'OpenPencil', 'loadContent failed: %{public}s', JSON.stringify(err))
        return
      }
      hilog.info(DOMAIN, 'OpenPencil', 'content loaded')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onWindowStageDestroy')
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'OpenPencil', 'Ability onBackground')
  }
}
