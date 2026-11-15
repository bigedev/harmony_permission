import {
  AbilityAware,
  AbilityPluginBinding,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { abilityAccessCtrl, bundleManager, common, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

const TAG: string = 'HarmonyPermissionPlugin';
const CHANNEL_NAME: string = 'harmony_permission';

/**
 * 通用运行时权限插件。
 *
 * 权限名由 Dart 侧以字符串传入（`ohos.permission.XXX`），这里只做
 * 「查询 / 申请 / 回结果」，不维护权限白名单 —— 新增权限只改 Dart 调用点与
 * 宿主的 module.json5 声明即可。
 *
 * user_grant 权限的弹窗必须挂在 **UIAbilityContext** 上，而 FlutterPluginBinding
 * 只给 ApplicationContext。这里实现 [AbilityAware]，由引擎在 attach UIAbility 时
 * 把 context 送进来，宿主不需要写任何注入代码。
 */
export default class HarmonyPermissionPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;
  private abilityContext: common.UIAbilityContext | null = null;

  getUniqueClassName(): string {
    return TAG;
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.channel !== null) {
      this.channel.setMethodCallHandler(null);
      this.channel = null;
    }
  }

  /** 引擎把插件挂到 UIAbility 时回调（含「插件后加入、引擎已 attach」的情况）。 */
  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.abilityContext = binding.getAbility().context as common.UIAbilityContext;
  }

  onDetachedFromAbility(): void {
    this.abilityContext = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    // 兜一层：参数畸形导致同步抛异常时，必须回结果，否则 Dart 侧 Future 永远挂着。
    try {
      this.dispatch(call, result);
    } catch (error) {
      const e = error as BusinessError;
      console.error(`${TAG}: 处理 ${call.method} 抛异常 msg=${e.message}`);
      result.error('internal_error', `${call.method} 处理失败：${e.message}`, null);
    }
  }

  private dispatch(call: MethodCall, result: MethodResult): void {
    if (call.method === 'check') {
      const permission: string = this.stringArgument(call, 'permission');
      if (permission.length === 0) {
        result.error('invalid_argument', 'permission 不能为空', null);
        return;
      }
      const tokenId: number = this.appTokenId();
      if (tokenId < 0) {
        // 查不到 token 就明确报错：不能把「查不了」答成「没授权」。
        result.error('no_token_id', '取不到应用的 accessTokenId', null);
        return;
      }
      result.success(this.isGranted(tokenId, permission));
      return;
    }
    if (call.method === 'request') {
      const permissions: string[] = this.stringListArgument(call, 'permissions');
      if (permissions.length === 0) {
        result.success([]);
        return;
      }
      const context: common.UIAbilityContext | null = this.abilityContext;
      if (context === null) {
        // 没有 UIAbilityContext 就弹不出授权框，明确报错而不是静默失败
        result.error('no_ability_context',
          'UIAbilityContext 尚未就绪：引擎还没有 attach 到 UIAbility', null);
        return;
      }
      this.requestPermissions(context, permissions)
        .then((items: ESObject[]) => {
          result.success(items);
        })
        .catch((error: BusinessError) => {
          console.error(`${TAG}: 申请权限失败 code=${error.code} msg=${error.message}`);
          result.error(String(error.code), error.message, null);
        });
      return;
    }
    result.notImplemented();
  }

  private isGranted(tokenId: number, permission: string): boolean {
    try {
      const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
      return atManager.checkAccessTokenSync(tokenId, permission as Permissions) ===
        abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (error) {
      const e = error as BusinessError;
      console.error(`${TAG}: 查询权限失败 permission=${permission} code=${e.code} msg=${e.message}`);
      return false;
    }
  }

  /**
   * 取本应用的 accessTokenId。
   *
   * 刻意不走 UIAbilityContext：`check` 只查状态、不弹窗，没理由依赖引擎有没有 attach
   * 到 UIAbility —— 依赖它会让「查不了」被答成「没授权」。
   */
  private appTokenId(): number {
    try {
      const info: bundleManager.BundleInfo = bundleManager.getBundleInfoForSelfSync(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      return info.appInfo.accessTokenId;
    } catch (error) {
      const e = error as BusinessError;
      console.error(`${TAG}: 取 accessTokenId 失败 code=${e.code} msg=${e.message}`);
      return -1;
    }
  }

  /**
   * 一次申请，逐个权限回一个 Map：
   * - `permission` / `authResult`：权限名与系统结果码（`0` 已授予 / `-1` 未授予 / `2` 无效请求）；
   * - `dialogShown`（API 12+）：本次是否真的弹了授权框。`authResult === -1` 时配合它才能区分
   *   「用户点了拒绝」和「系统已经不弹框了，得去设置里改」；
   * - `errorReason`（API 18+）：申请失败的原因码（未声明 / 权限名无效 / 未同意隐私声明 …）。
   *
   * 旧系统取不到的字段就不放键，由 Dart 侧读成 `null`（不能默认 `false`，否则「不知道」会被
   * 当成「没弹框」）。顺序以 `response.permissions` 为准：系统可能过滤掉未声明的权限，
   * 不能拿入参下标硬对。
   */
  private async requestPermissions(context: common.UIAbilityContext,
    permissions: string[]): Promise<ESObject[]> {
    const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    const response = await atManager.requestPermissionsFromUser(context, permissions as Permissions[]);
    const requested: string[] = response.permissions !== undefined ? response.permissions : permissions;
    const dialogs: boolean[] | undefined = response.dialogShownResults;
    const reasons: number[] | undefined = response.errorReasons;
    const items: ESObject[] = [];
    for (let i = 0; i < response.authResults.length; i++) {
      const item: Map<string, ESObject> = new Map<string, ESObject>();
      item.set('permission', i < requested.length ? requested[i] : permissions[i]);
      item.set('authResult', response.authResults[i]);
      if (dialogs !== undefined && i < dialogs.length) {
        item.set('dialogShown', dialogs[i]);
      }
      if (reasons !== undefined && i < reasons.length) {
        item.set('errorReason', reasons[i]);
      }
      items.push(item);
    }
    console.info(`${TAG}: 申请权限 permissions=${JSON.stringify(requested)}`
      + ` results=${JSON.stringify(response.authResults)}`
      + ` dialogs=${JSON.stringify(dialogs)} reasons=${JSON.stringify(reasons)}`);
    return items;
  }

  private stringArgument(call: MethodCall, name: string): string {
    const value: ESObject = call.argument(name);
    if (typeof value === 'string') {
      return value as string;
    }
    return '';
  }

  /** 参数缺失或类型不对时回空数组，别让 `null.length` 把整个通道打挂。 */
  private stringListArgument(call: MethodCall, name: string): string[] {
    const result: string[] = [];
    const raw: ESObject = call.argument(name);
    if (!Array.isArray(raw)) {
      return result;
    }
    const items: ESObject[] = raw as ESObject[];
    for (let i = 0; i < items.length; i++) {
      const item: ESObject = items[i] as ESObject;
      if (typeof item === 'string') {
        result.push(item as string);
      }
    }
    return result;
  }
}
