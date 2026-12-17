import { webview } from '@kit.ArkWeb'
import { BusinessError } from '@kit.BasicServicesKit'
import { common } from '@kit.AbilityKit'
import { AppSource } from '../common/AppSource'
import { LocalAssetHandler } from '../common/LocalAssetHandler'

class ExternalLinkBridge {
  private readonly openHandler: (url: string) => void

  constructor(openHandler: (url: string) => void) {
    this.openHandler = openHandler
  }

  openExternal(url: string): void {
    this.openHandler(url)
  }
}

@Entry
@Component
struct Index {
  controller: webview.WebviewController = new webview.WebviewController()
  @State pageUrl: string = AppSource.entryUrl()
  @State loading: boolean = true
  @State loadError: string = ''
  assetHandler: LocalAssetHandler | undefined = undefined
  bridge: ExternalLinkBridge = new ExternalLinkBridge((url: string) => {
    this.openExternal(url)
  })

  aboutToAppear(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    if (AppSource.mode === 'local' && context) {
      this.assetHandler = new LocalAssetHandler(context)
    }
  }

  private openExternal(url: string): void {
    if (!url.startsWith('http://') && !url.startsWith('https://') && !url.startsWith('mailto:')) {
      return
    }
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    if (!context) {
      return
    }
    context.startAbility({
      action: 'ohos.want.action.viewData',
      uri: url
    }).catch((error: BusinessError) => {
      console.error(`[openpencil] openExternal failed: ${error.code} ${error.message}`)
    })
  }

  private reloadPage(): void {
    this.loadError = ''
    this.loading = true
    try {
      this.controller.loadUrl(this.pageUrl)
    } catch (error) {
      const err = error as BusinessError
      this.loadError = `Reload failed: ${err.message}`
      this.loading = false
    }
  }

  private onControllerReady(): void {
    if (this.assetHandler) {
      try {
        this.assetHandler.attach(this.controller)
      } catch (error) {
        const err = error as BusinessError
        console.error(`[openpencil] setWebSchemeHandler failed: ${err.code} ${err.message}`)
      }
    }
  }

  private describeLoadFailure(): string {
    const target = this.pageUrl
    if (AppSource.mode === 'lan') {
      return `Cannot reach ${target}. On the PC: (1) bun install && bun run build:packages && bun run dev  (2) hdc rport tcp:1420 tcp:1420  so the tablet tunnel works over wireless debug.`
    }
    if (AppSource.mode === 'remote') {
      return `Cannot reach ${target}. Open that URL in Huawei Browser on the MatePad. If the browser also fails, set AppSource.mode to lan or local.`
    }
    return `Cannot load local OpenPencil. Run: bun run harmony:pack`
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Web({ src: this.pageUrl, controller: this.controller })
        .width('100%')
        .height('100%')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .databaseAccess(true)
        .fileAccess(true)
        .imageAccess(true)
        .onlineImageAccess(true)
        .geolocationAccess(false)
        .mixedMode(MixedMode.All)
        .cacheMode(CacheMode.Default)
        .zoomAccess(true)
        .verticalScrollBarAccess(false)
        .horizontalScrollBarAccess(false)
        .darkMode(WebDarkMode.Auto)
        .backgroundColor('#1e1e1e')
        .javaScriptProxy({
          object: this.bridge,
          name: 'openPencilHarmony',
          methodList: ['openExternal'],
          controller: this.controller
        })
        .onControllerAttached(() => {
          this.onControllerReady()
        })
        .onPageBegin(() => {
          this.loading = true
          this.loadError = ''
        })
        .onPageEnd(() => {
          this.loading = false
        })
        .onProgressChange((event) => {
          if (event && event.newProgress >= 85) {
            this.loading = false
          }
        })
        .onErrorReceive((event) => {
          // Only the main document — subresource noise must not cover a working page.
          if (!event || !event.request.isMainFrame()) {
            return
          }
          this.loading = false
          this.loadError = this.describeLoadFailure()
        })
        .onHttpErrorReceive((_event) => {
        })
        .onPermissionRequest((event) => {
          if (event) {
            event.request.grant(event.request.getAccessibleResource())
          }
        })
        .onLoadIntercept((event) => {
          const request = event?.data
          if (!request) {
            return false
          }
          const url = request.getRequestUrl()
          if (!request.isMainFrame()) {
            return false
          }
          if (url.startsWith('mailto:')) {
            this.openExternal(url)
            return true
          }
          // Keep all http(s) navigations inside ArkWeb (no system browser bounce).
          return false
        })

      if (this.loading && this.loadError.length === 0) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#F5F5EF')
          Text('Loading OpenPencil…')
            .fontColor('#F5F5EF')
            .fontSize(14)
            .margin({ top: 12 })
          Text(this.pageUrl)
            .fontColor('#A0A0A0')
            .fontSize(11)
            .margin({ top: 8 })
            .textAlign(TextAlign.Center)
        }
        .padding(24)
        .backgroundColor('#CC1e1e1e')
        .borderRadius(12)
        .constraintSize({ maxWidth: '90%' })
      }

      if (this.loadError.length > 0) {
        Column({ space: 12 }) {
          Text(this.loadError)
            .fontColor('#F5F5EF')
            .fontSize(13)
            .textAlign(TextAlign.Start)
          Button('Reload')
            .onClick(() => {
              this.reloadPage()
            })
        }
        .width('90%')
        .padding(24)
        .backgroundColor('#CC1e1e1e')
        .borderRadius(12)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1e1e1e')
  }
}
