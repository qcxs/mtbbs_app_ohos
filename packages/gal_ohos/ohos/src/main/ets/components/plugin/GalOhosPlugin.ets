import {
  AbilityPluginBinding,
  BinaryMessenger,
  FlutterPlugin,
  FlutterPluginBinding,
  Log,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { common, UIAbility } from '@kit.AbilityKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG: string = 'GalOhos';
/** 通道名由 gal 包固定（见 gal/lib/src/gal_method_channel.dart） */
const CHANNEL: string = 'gal';

/** 与 gal 的 GalExceptionType.code 对齐 */
const CODE_ACCESS_DENIED: string = 'ACCESS_DENIED';
const CODE_NOT_SUPPORTED_FORMAT: string = 'NOT_SUPPORTED_FORMAT';
const CODE_UNEXPECTED: string = 'UNEXPECTED';

/**
 * `gal` 的鸿蒙原生实现。
 *
 * 与 Android/iOS 的差异：鸿蒙没有“写相册”的运行时权限，落库走系统的
 * `showAssetsCreationDialog`（由用户在系统弹窗里确认），确认后返回可写的
 * 媒体 URI，插件再把字节写进去。因此 `hasAccess`/`requestAccess` 恒为 true，
 * 真正的用户授权发生在保存那一刻。
 *
 * Dart 侧无需改动：`gal` 自带 `MethodChannel('gal')`，本插件应答同名通道。
 */
export default class GalOhosPlugin implements FlutterPlugin, MethodCallHandler {
  private channel: MethodChannel | null = null;
  private ability: UIAbility | null = null;
  private pluginBinding: FlutterPluginBinding | null = null;

  getUniqueClassName(): string {
    return 'GalOhosPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.pluginBinding = binding;
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.pluginBinding = null;
    this.channel?.setMethodCallHandler(null);
    this.channel = null;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.ability = binding.getAbility();
    const messenger = this.pluginBinding?.getBinaryMessenger() as BinaryMessenger;
    const channel = new MethodChannel(messenger, CHANNEL);
    channel.setMethodCallHandler(this);
    this.channel = channel;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'putImageBytes':
        this.putImageBytes(call, result);
        break;
      case 'putImage':
        this.putFile(call, result, false);
        break;
      case 'putVideo':
        this.putFile(call, result, true);
        break;
      case 'hasAccess':
      case 'requestAccess':
        // 鸿蒙在保存时由系统弹窗授权，这里恒为可用
        result.success(true);
        break;
      case 'open':
        // App 侧未使用“打开相册”入口，按成功空操作处理
        result.success(null);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  private context(): common.UIAbilityContext | null {
    return this.ability?.context as common.UIAbilityContext ?? null;
  }

  private async putImageBytes(call: MethodCall, result: MethodResult): Promise<void> {
    const bytes = call.argument('bytes') as Uint8Array | null;
    const nameArg = call.argument('name') as string | null;
    if (bytes === null || bytes.length === 0) {
      result.error(CODE_UNEXPECTED, 'bytes 必填', null);
      return;
    }
    const name = nameArg === null || nameArg.length === 0 ? 'MTBBS_' + Date.now() : nameArg;
    try {
      await this.writeToGallery(bytes, name, false);
      result.success(null);
    } catch (e) {
      this.fail(result, e);
    }
  }

  private async putFile(call: MethodCall, result: MethodResult, isVideo: boolean): Promise<void> {
    const path = call.argument('path') as string | null;
    if (path === null || path.length === 0) {
      result.error(CODE_UNEXPECTED, 'path 必填', null);
      return;
    }
    let file: fs.File | null = null;
    try {
      file = fs.openSync(path, fs.OpenMode.READ_ONLY);
      const stat = fs.statSync(file.fd);
      const buffer = new ArrayBuffer(stat.size);
      fs.readSync(file.fd, buffer);
      const name = this.baseName(path);
      await this.writeToGallery(new Uint8Array(buffer), name, isVideo);
      result.success(null);
    } catch (e) {
      this.fail(result, e);
    } finally {
      if (file !== null) {
        fs.closeSync(file);
      }
    }
  }

  /**
   * 先落一个临时文件，再调系统「创建媒体资源」弹窗，让系统把它复制进相册。
   *
   * 注意：`showAssetsCreationDialog` 的 `srcFileUris` **不能为空**
   * （原生直接报 401 `must be an array with size between 1 and 100`），
   * 因此必须先写缓存临时文件；弹窗结束后（无论确认还是取消）删除它。
   */
  private async writeToGallery(bytes: Uint8Array, rawName: string, isVideo: boolean): Promise<void> {
    const context = this.context();
    if (context === null) {
      throw new Error('save failed: no foreground ability');
    }
    const title = this.titleOf(rawName);
    const extension = this.extensionOf(rawName, isVideo);
    const dir = context.cacheDir + '/gal';
    fs.mkdirSync(dir, true);
    const tempPath = dir + '/' + title + '_' + Date.now() + '.' + extension;
    const temp = fs.openSync(tempPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    try {
      fs.writeSync(temp.fd, bytes.buffer);
      fs.fsyncSync(temp.fd);
    } finally {
      fs.closeSync(temp);
    }

    const config: photoAccessHelper.PhotoCreationConfig = {
      title: title,
      fileNameExtension: extension,
      photoType: isVideo ? photoAccessHelper.PhotoType.VIDEO : photoAccessHelper.PhotoType.IMAGE,
    };
    const helper = photoAccessHelper.getPhotoAccessHelper(context);
    try {
      const uris = await helper.showAssetsCreationDialog(['file://' + tempPath], [config]);
      if (uris === null || uris.length === 0) {
        throw new Error(CODE_ACCESS_DENIED + ': user canceled the gallery dialog');
      }
    } finally {
      try {
        fs.unlinkSync(tempPath);
      } catch (e) {
        Log.w(TAG, 'remove temp file failed: ' + JSON.stringify(e));
      }
    }
  }

  private baseName(path: string): string {
    const raw = path.substring(path.lastIndexOf('/') + 1);
    try {
      return decodeURIComponent(raw);
    } catch (e) {
      return raw;
    }
  }

  private titleOf(rawName: string): string {
    const dot = rawName.lastIndexOf('.');
    return dot > 0 ? rawName.substring(0, dot) : rawName;
  }

  private extensionOf(rawName: string, isVideo: boolean): string {
    const dot = rawName.lastIndexOf('.');
    if (dot > 0 && dot < rawName.length - 1) {
      return rawName.substring(dot + 1).toLowerCase();
    }
    return isVideo ? 'mp4' : 'png';
  }

  private fail(result: MethodResult, e: Object): void {
    const message = e instanceof Error ? e.message : JSON.stringify(e);
    const code = message.startsWith(CODE_ACCESS_DENIED) ? CODE_ACCESS_DENIED : CODE_UNEXPECTED;
    const err = e as BusinessError;
    Log.e(TAG, 'save failed: ' + message + ' ' + JSON.stringify(err));
    result.error(code, message, null);
  }
}
