import { webview, WebNetErrorList } from '@kit.ArkWeb'
import { BusinessError } from '@kit.BasicServicesKit'
import { buffer } from '@kit.ArkTS'
import { common } from '@kit.AbilityKit'
import { AppSource } from './AppSource'

class ParsedHttpsUrl {
  host: string
  pathname: string

  constructor(host: string, pathname: string) {
    this.host = host
    this.pathname = pathname
  }
}

class MimeTable {
  private readonly byExt: Map<string, string> = new Map([
    ['html', 'text/html'],
    ['htm', 'text/html'],
    ['js', 'text/javascript'],
    ['mjs', 'text/javascript'],
    ['css', 'text/css'],
    ['json', 'application/json'],
    ['webmanifest', 'application/manifest+json'],
    ['wasm', 'application/wasm'],
    ['png', 'image/png'],
    ['jpg', 'image/jpeg'],
    ['jpeg', 'image/jpeg'],
    ['gif', 'image/gif'],
    ['webp', 'image/webp'],
    ['svg', 'image/svg+xml'],
    ['ico', 'image/x-icon'],
    ['woff', 'font/woff'],
    ['woff2', 'font/woff2'],
    ['ttf', 'font/ttf'],
    ['otf', 'font/otf'],
    ['map', 'application/json'],
    ['txt', 'text/plain']
  ])

  lookup(ext: string): string {
    const mime = this.byExt.get(ext)
    if (mime === undefined) {
      return 'application/octet-stream'
    }
    return mime
  }
}

/**
 * Character encodings belong on text responses only. WebAssembly streaming compile
 * requires Content-Type to be exactly `application/wasm` with no parameters
 * (https://www.w3.org/TR/wasm-web-api-2/); ArkWeb appends charset from setEncoding.
 */
function encodingForMime(mime: string): string | undefined {
  if (mime.startsWith('text/') ||
    mime === 'application/json' ||
    mime === 'application/manifest+json' ||
    mime === 'image/svg+xml') {
    return 'utf-8'
  }
  return undefined
}

const MIME_TABLE: MimeTable = new MimeTable()

/** Serves packed Vite assets for https://openpencil.local/ from rawfile/openpencil. */
export class LocalAssetHandler {
  private readonly context: common.UIAbilityContext
  readonly schemeHandler: webview.WebSchemeHandler = new webview.WebSchemeHandler()

  constructor(context: common.UIAbilityContext) {
    this.context = context
    this.schemeHandler.onRequestStart((request: webview.WebSchemeHandlerRequest,
      resourceHandler: webview.WebResourceHandler): boolean => {
      return this.onRequestStart(request, resourceHandler)
    })
    this.schemeHandler.onRequestStop((_request: webview.WebSchemeHandlerRequest): void => {
    })
  }

  attach(controller: webview.WebviewController): void {
    try {
      controller.setWebSchemeHandler('https', this.schemeHandler)
    } catch (error) {
      const err = error as BusinessError
      console.error(`[openpencil] setWebSchemeHandler failed: ${err.code} ${err.message}`)
    }
  }

  private onRequestStart(request: webview.WebSchemeHandlerRequest,
    resourceHandler: webview.WebResourceHandler): boolean {
    const url = request.getRequestUrl()
    const parts = LocalAssetHandler.parseHttpsUrl(url)
    if (parts === null || !AppSource.isLocalHost(parts.host)) {
      return false
    }
    const pathname = parts.pathname

    const relativePath = this.resolveRawfilePath(pathname)
    try {
      const bytes = this.context.resourceManager.getRawFileContentSync(relativePath)
      const mime = this.mimeForPath(relativePath)
      const response = new webview.WebSchemeHandlerResponse()
      response.setNetErrorCode(WebNetErrorList.NET_OK)
      response.setStatus(200)
      response.setStatusText('OK')
      response.setMimeType(mime)
      // Do not setEncoding on wasm/binary: ArkWeb adds charset to Content-Type,
      // and streaming compile requires exactly `application/wasm` with no parameters.
      const encoding = encodingForMime(mime)
      if (encoding !== undefined) {
        response.setEncoding(encoding)
      }
      response.setHeaderByName('Cache-Control', 'no-cache', true)
      const body = buffer.from(bytes.buffer)
      resourceHandler.didReceiveResponse(response)
      resourceHandler.didReceiveResponseBody(body.buffer)
      resourceHandler.didFinish()
    } catch (error) {
      const err = error as BusinessError
      console.error(`[openpencil] rawfile miss ${relativePath}: ${err.code} ${err.message}`)
      this.fail(resourceHandler, 404)
    }
    return true
  }

  private static parseHttpsUrl(url: string): ParsedHttpsUrl | null {
    const prefix = 'https://'
    if (!url.startsWith(prefix)) {
      return null
    }
    const rest = url.substring(prefix.length)
    const slash = rest.indexOf('/')
    const hostPort = slash >= 0 ? rest.substring(0, slash) : rest
    const pathAndQuery = slash >= 0 ? rest.substring(slash) : '/'
    let host = hostPort
    const colon = hostPort.indexOf(':')
    if (colon >= 0) {
      host = hostPort.substring(0, colon)
    }
    const query = pathAndQuery.indexOf('?')
    const pathname = query >= 0 ? pathAndQuery.substring(0, query) : pathAndQuery
    return new ParsedHttpsUrl(host, pathname)
  }

  private resolveRawfilePath(pathname: string): string {
    let path = pathname
    if (path.startsWith('/')) {
      path = path.substring(1)
    }
    if (path.length === 0 || path.endsWith('/')) {
      path = `${path}index.html`
    }
    // SPA fallback: unknown extensionless routes serve index.html
    if (!path.includes('.') && !path.endsWith('.html')) {
      path = 'index.html'
    }
    return `${AppSource.rawfileRoot}/${path}`
  }

  private mimeForPath(path: string): string {
    const dot = path.lastIndexOf('.')
    if (dot < 0) {
      return 'application/octet-stream'
    }
    const ext = path.substring(dot + 1).toLowerCase()
    return MIME_TABLE.lookup(ext)
  }

  private fail(resourceHandler: webview.WebResourceHandler, status: number): void {
    try {
      const response = new webview.WebSchemeHandlerResponse()
      response.setNetErrorCode(WebNetErrorList.NET_OK)
      response.setStatus(status)
      response.setStatusText(status === 404 ? 'Not Found' : 'Error')
      response.setMimeType('text/plain')
      response.setEncoding('utf-8')
      const message = `OpenPencil asset error ${status}`
      const encoded = new Uint8Array(message.length)
      for (let i = 0; i < message.length; i++) {
        encoded[i] = message.charCodeAt(i)
      }
      resourceHandler.didReceiveResponse(response)
      resourceHandler.didReceiveResponseBody(encoded.buffer)
      resourceHandler.didFinish()
    } catch (_error) {
      try {
        resourceHandler.didFail(WebNetErrorList.ERR_FAILED)
      } catch (__error) {
        // ignore
      }
    }
  }
}
