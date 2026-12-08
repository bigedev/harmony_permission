// GENERATED FILE — 由 tool/sync_permissions.dart 生成，请勿手改。
//
// 重新生成：dart run tool/sync_permissions.dart
// 来源：华为开发者文档「应用权限」各分类页
//       https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions
// 抓取时间：2026-12-08T17:32:15.201663
// 文档更新时间：开放权限（系统授权） 2026-11-11 10:59；开放权限（用户授权） 2026-09-09 14:54；受限开放权限 2026-12-08 16:50；企业类应用可用权限 2026-12-08 16:50；MDM 应用可用权限 2026-12-08 16:50
// 权限数量：300（其中 300 个带官方说明）
//
// 用法：HarmonyPermission.check(OhosPermission.readPasteboard)
// 新增权限后重跑脚本即可；申请前仍别忘了在宿主的 module.json5 里声明。

/// 权限级别（华为文档「权限级别」）。
enum PermissionLevel {
  normal('normal'),
  systemBasic('system_basic'),
  systemCore('system_core');

  const PermissionLevel(this.value);

  /// 官方文档里的原字符串，例如 `system_basic`。
  final String value;

  @override
  String toString() => value;
}

/// 授权方式（华为文档「授权方式」）。
enum PermissionGrantMode {
  systemGrant('system_grant'),
  userGrant('user_grant'),
  manualSettings('manual_settings');

  const PermissionGrantMode(this.value);

  /// 官方文档里的原字符串，例如 `user_grant`。
  final String value;

  @override
  String toString() => value;
}

/// 权限所在的官方分类页。
///
/// [restricted]（受限开放权限）即需要在签名 Profile 里声明 `acls` 的那一类。
enum PermissionCategory {
  openSystemGrant('开放权限（系统授权）'),
  openUserGrant('开放权限（用户授权）'),
  restricted('受限开放权限'),
  enterprise('企业类应用可用权限'),
  mdm('MDM 应用可用权限');

  const PermissionCategory(this.label);

  /// 官方分类页标题。
  final String label;

  @override
  String toString() => label;
}

/// 本次快照对应的华为文档各分类页「更新时间」。
///
/// 官方没有给权限列表单独的版本号，页面底部的更新时间是唯一可锚定的基点：
/// 与官网当前页面比对，即可判断本库是否过期。
const Map<PermissionCategory, String> permissionsDocUpdatedAt =
    <PermissionCategory, String>{
  PermissionCategory.openSystemGrant: '2026-11-11 10:59',
  PermissionCategory.openUserGrant: '2026-09-09 14:54',
  PermissionCategory.restricted: '2026-12-08 16:50',
  PermissionCategory.enterprise: '2026-12-08 16:50',
  PermissionCategory.mdm: '2026-12-08 16:50',
};

/// 本文件生成时间（重跑 `tool/sync_permissions.dart` 即刷新）。
const String permissionsGeneratedAt = '2026-12-08T17:32:15.201663';

/// 鸿蒙权限名（`ohos.permission.*`）的枚举形态。
///
/// [value] 是声明在 module.json5 里的原字符串；[description] 是官方文档里的
/// 一句话说明；[level] / [grantMode] / [category] / [since] / [changeNote]
/// 依次对应文档里的权限级别、授权方式、分类页、起始版本与变更信息。
enum OhosPermission {
  /// ohos.permission.ACCELEROMETER · normal · system_grant · since 7
  ///
  /// 允许应用读取加速度传感器的数据。
  accelerometer(
    'ohos.permission.ACCELEROMETER',
    '允许应用读取加速度传感器的数据。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.ACCESS_BIOMETRIC · normal · system_grant · since 6
  ///
  /// 允许应用使用生物特征识别能力进行身份认证。
  accessBiometric(
    'ohos.permission.ACCESS_BIOMETRIC',
    '允许应用使用生物特征识别能力进行身份认证。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 6,
  ),
  /// ohos.permission.ACCESS_BLUETOOTH · normal · user_grant · since 10
  ///
  /// 允许应用接入蓝牙并使用蓝牙功能。
  accessBluetooth(
    'ohos.permission.ACCESS_BLUETOOTH',
    '允许应用接入蓝牙并使用蓝牙功能。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 10,
  ),
  /// ohos.permission.ACCESS_BOARD_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用获取设备硬件信息。
  accessBoardInfo(
    'ohos.permission.ACCESS_BOARD_INFO',
    '允许应用获取设备硬件信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.ACCESS_CAR_AUDIO · normal · system_grant · since 26
  ///
  /// 允许应用访问和管理车载音频。
  accessCarAudio(
    'ohos.permission.ACCESS_CAR_AUDIO',
    '允许应用访问和管理车载音频。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.ACCESS_CAR_DISTRIBUTED_ENGINE · normal · system_grant · since 12
  ///
  /// 允许应用访问出行分布式业务引擎。
  accessCarDistributedEngine(
    'ohos.permission.ACCESS_CAR_DISTRIBUTED_ENGINE',
    '允许应用访问出行分布式业务引擎。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 12,
  ),
  /// ohos.permission.ACCESS_CERT_MANAGER · normal · system_grant · since 9
  ///
  /// 允许应用进行查询证书及私有凭据等操作。
  accessCertManager(
    'ohos.permission.ACCESS_CERT_MANAGER',
    '允许应用进行查询证书及私有凭据等操作。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 9,
  ),
  /// ohos.permission.ACCESS_DDK_DRIVERS · system_basic · system_grant · since 18
  ///
  /// 允许扩展外设驱动客户端绑定到扩展外设驱动服务端。
  accessDdkDrivers(
    'ohos.permission.ACCESS_DDK_DRIVERS',
    '允许扩展外设驱动客户端绑定到扩展外设驱动服务端。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
  ),
  /// ohos.permission.ACCESS_DDK_HID · system_basic · system_grant · since 11
  ///
  /// 允许扩展外设驱动访问HID DDK接口开发HID类扩展外设驱动。
  accessDdkHid(
    'ohos.permission.ACCESS_DDK_HID',
    '允许扩展外设驱动访问HID DDK接口开发HID类扩展外设驱动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 11,
  ),
  /// ohos.permission.ACCESS_DDK_SCSI_PERIPHERAL · system_basic · system_grant · since 18
  ///
  /// 允许扩展外设驱动访问SCSI DDK接口开发SCSI Peripheral扩展外设驱动。
  accessDdkScsiPeripheral(
    'ohos.permission.ACCESS_DDK_SCSI_PERIPHERAL',
    '允许扩展外设驱动访问SCSI DDK接口开发SCSI Peripheral扩展外设驱动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
  ),
  /// ohos.permission.ACCESS_DDK_USB · system_basic · system_grant · since 11
  ///
  /// 允许扩展外设驱动访问USB DDK接口开发USB总线扩展外设驱动。
  accessDdkUsb(
    'ohos.permission.ACCESS_DDK_USB',
    '允许扩展外设驱动访问USB DDK接口开发USB总线扩展外设驱动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 11,
  ),
  /// ohos.permission.ACCESS_DDK_USB_SERIAL · system_basic · system_grant · since 18
  ///
  /// 允许扩展外设驱动访问USBSerial DDK接口开发USB Serial扩展外设驱动。
  accessDdkUsbSerial(
    'ohos.permission.ACCESS_DDK_USB_SERIAL',
    '允许扩展外设驱动访问USBSerial DDK接口开发USB Serial扩展外设驱动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
  ),
  /// ohos.permission.ACCESS_DIGITAL_IDENTITY · system_basic · system_grant · since 26
  ///
  /// 允许应用使用数字身份服务导入数字凭证。
  accessDigitalIdentity(
    'ohos.permission.ACCESS_DIGITAL_IDENTITY',
    '允许应用使用数字身份服务导入数字凭证。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.ACCESS_DISK_PHY_INFO · system_basic · system_grant · since 15
  ///
  /// 允许应用获取硬盘的硬件信息。
  accessDiskPhyInfo(
    'ohos.permission.ACCESS_DISK_PHY_INFO',
    '允许应用获取硬盘的硬件信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.ACCESS_DLP_SERVICE · system_basic · system_grant · since 26
  ///
  /// 允许应用或服务使用DLP提供的注册、解注册连云插件功能。
  accessDlpService(
    'ohos.permission.ACCESS_DLP_SERVICE',
    '允许应用或服务使用DLP提供的注册、解注册连云插件功能。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.ACCESS_ENTERPRISE_USER_TRUSTED_CERT · system_basic · system_grant · since 18
  ///
  /// 允许应用管理企业设备的用户CA证书。
  accessEnterpriseUserTrustedCert(
    'ohos.permission.ACCESS_ENTERPRISE_USER_TRUSTED_CERT',
    '允许应用管理企业设备的用户CA证书。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.ACCESS_EXTENSIONAL_DEVICE_DRIVER · normal · system_grant · since 11
  ///
  /// 允许应用使用外接设备增强功能。
  accessExtensionalDeviceDriver(
    'ohos.permission.ACCESS_EXTENSIONAL_DEVICE_DRIVER',
    '允许应用使用外接设备增强功能。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 11,
  ),
  /// ohos.permission.ACCESS_FIDO2_ONLINEAUTH · system_basic · system_grant · since 20
  ///
  /// 允许应用使用通行密钥服务的NDK。
  accessFido2Onlineauth(
    'ohos.permission.ACCESS_FIDO2_ONLINEAUTH',
    '允许应用使用通行密钥服务的NDK。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.ACCESS_GAME_BUDDY_SERVICE · system_basic · system_grant · since 26
  ///
  /// 允许应用访问游戏伴随服务。
  ///
  /// 变更信息：从API版本26.0.0开始，增加支持在平板、PC/2in1、TV上申请。
  accessGameBuddyService(
    'ohos.permission.ACCESS_GAME_BUDDY_SERVICE',
    '允许应用访问游戏伴随服务。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
    changeNote: '从API版本26.0.0开始，增加支持在平板、PC/2in1、TV上申请。',
  ),
  /// ohos.permission.ACCESS_NEARLINK · normal · user_grant · since 12
  ///
  /// 允许应用接入星闪并使用星闪能力，例如配对、连接外围设备等。
  accessNearlink(
    'ohos.permission.ACCESS_NEARLINK',
    '允许应用接入星闪并使用星闪能力，例如配对、连接外围设备等。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 12,
  ),
  /// ohos.permission.ACCESS_NET_TRACE_INFO · system_basic · system_grant · since 20
  ///
  /// 允许应用使用网络探测和获取TraceRoute信息的维测能力，用于检测网络时延较大的可能故障原因。
  accessNetTraceInfo(
    'ohos.permission.ACCESS_NET_TRACE_INFO',
    '允许应用使用网络探测和获取TraceRoute信息的维测能力，用于检测网络时延较大的可能故障原因。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.ACCESS_NOTIFICATION_POLICY · normal · system_grant · since 7
  ///
  /// 在本设备上允许应用访问通知策略。
  accessNotificationPolicy(
    'ohos.permission.ACCESS_NOTIFICATION_POLICY',
    '在本设备上允许应用访问通知策略。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.ACCESS_SERVICE_NAVIGATION_INFO · normal · system_grant · since 12
  ///
  /// 允许应用访问导航信息服务。
  accessServiceNavigationInfo(
    'ohos.permission.ACCESS_SERVICE_NAVIGATION_INFO',
    '允许应用访问导航信息服务。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 12,
  ),
  /// ohos.permission.ACCESS_SE_KEY · system_basic · system_grant · since 26
  ///
  /// 允许应用生成、使用、删除安全芯片密钥。
  accessSeKey(
    'ohos.permission.ACCESS_SE_KEY',
    '允许应用生成、使用、删除安全芯片密钥。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.ACCESS_USER_FULL_DISK · system_basic · manual_settings · since 22
  ///
  /// 允许应用无需弹窗访问用户公共路径。
  accessUserFullDisk(
    'ohos.permission.ACCESS_USER_FULL_DISK',
    '允许应用无需弹窗访问用户公共路径。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.manualSettings,
    category: PermissionCategory.restricted,
    since: 22,
  ),
  /// ohos.permission.ACCESS_USER_PASSIVE_RECOGNITION · normal · system_grant · since 26
  ///
  /// 允许应用识别当前使用者是否为用户本人。
  accessUserPassiveRecognition(
    'ohos.permission.ACCESS_USER_PASSIVE_RECOGNITION',
    '允许应用识别当前使用者是否为用户本人。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.ACCESS_VIRTUAL_SCREEN · system_basic · system_grant · since 16
  ///
  /// 允许应用管控虚拟屏。
  accessVirtualScreen(
    'ohos.permission.ACCESS_VIRTUAL_SCREEN',
    '允许应用管控虚拟屏。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 16,
  ),
  /// ohos.permission.ACTIVITY_MOTION · normal · user_grant · since 7
  ///
  /// 允许应用读取用户的运动状态。
  activityMotion(
    'ohos.permission.ACTIVITY_MOTION',
    '允许应用读取用户的运动状态。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.ALLOW_ACCESSORY_ACCESS · system_basic · system_grant · since 26
  ///
  /// 允许应用使用配件接入服务完成配件关联和自动唤醒等功能。
  allowAccessoryAccess(
    'ohos.permission.ALLOW_ACCESSORY_ACCESS',
    '允许应用使用配件接入服务完成配件关联和自动唤醒等功能。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.ALLOW_COREDUMP · normal · system_grant · since 23
  ///
  /// 允许系统将应用进程的内存转储到应用沙箱。
  allowCoredump(
    'ohos.permission.ALLOW_COREDUMP',
    '允许系统将应用进程的内存转储到应用沙箱。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 23,
  ),
  /// ohos.permission.ALLOW_EXTERNAL_NATIVE_CODE · system_basic · system_grant · since 23
  ///
  /// 允许应用使用外部native程序。
  allowExternalNativeCode(
    'ohos.permission.ALLOW_EXTERNAL_NATIVE_CODE',
    '允许应用使用外部native程序。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 23,
  ),
  /// ohos.permission.ALLOW_USE_BM · system_basic · system_grant · since 26
  ///
  /// 允许应用在开发者模式下调用BM工具。
  allowUseBm(
    'ohos.permission.ALLOW_USE_BM',
    '允许应用在开发者模式下调用BM工具。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.APPROXIMATELY_LOCATION · normal · user_grant · since 9
  ///
  /// 允许应用获取设备模糊位置信息。
  approximatelyLocation(
    'ohos.permission.APPROXIMATELY_LOCATION',
    '允许应用获取设备模糊位置信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 9,
  ),
  /// ohos.permission.APP_TRACKING_CONSENT · normal · user_grant · since 9
  ///
  /// 允许应用读取开放匿名设备标识符。
  appTrackingConsent(
    'ohos.permission.APP_TRACKING_CONSENT',
    '允许应用读取开放匿名设备标识符。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 9,
  ),
  /// ohos.permission.AUTO_RESTORE_MAIN_WINDOW · system_basic · system_grant · since 24
  ///
  /// 允许创建闪控球的应用在后台时，不通过用户点击闪控球的方式，直接调用 restoreMainWindow 接口将应用自身恢复到前台。
  autoRestoreMainWindow(
    'ohos.permission.AUTO_RESTORE_MAIN_WINDOW',
    '允许创建闪控球的应用在后台时，不通过用户点击闪控球的方式，直接调用 restoreMainWindow 接口将应用自身恢复到前台。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.BACKGROUND_MANAGER_POWER_SAVE_MODE · normal · system_grant · since 20
  ///
  /// 允许应用设置自身进程的省电模式。
  backgroundManagerPowerSaveMode(
    'ohos.permission.BACKGROUND_MANAGER_POWER_SAVE_MODE',
    '允许应用设置自身进程的省电模式。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.CALL_TPM_CMD · system_basic · system_grant · since 20
  ///
  /// 允许应用调用TPM（Trusted Platform Module）命令。
  callTpmCmd(
    'ohos.permission.CALL_TPM_CMD',
    '允许应用调用TPM（Trusted Platform Module）命令。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.CAMERA · normal · user_grant · since 9
  ///
  /// 允许应用使用相机。
  camera(
    'ohos.permission.CAMERA',
    '允许应用使用相机。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 9,
  ),
  /// ohos.permission.CAPTURE_PLAYBACK_DOWNLINK · system_basic · system_grant · since 26
  ///
  /// 允许应用录制蜂窝通话下行数据。
  capturePlaybackDownlink(
    'ohos.permission.CAPTURE_PLAYBACK_DOWNLINK',
    '允许应用录制蜂窝通话下行数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.CHECK_CALL_LOG · system_basic · system_grant · since 24
  ///
  /// 允许应用根据特定条件(手机号码、通话时长)，查询指定时间内系统是否存在匹配的通话记录。
  checkCallLog(
    'ohos.permission.CHECK_CALL_LOG',
    '允许应用根据特定条件(手机号码、通话时长)，查询指定时间内系统是否存在匹配的通话记录。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.CLEAN_BACKGROUND_PROCESSES · normal · system_grant · since 7
  ///
  /// 允许应用根据其包名来识别并清理相关的后台进程。
  cleanBackgroundProcesses(
    'ohos.permission.CLEAN_BACKGROUND_PROCESSES',
    '允许应用根据其包名来识别并清理相关的后台进程。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.COMMONEVENT_STICKY · normal · system_grant · since 7
  ///
  /// 允许应用发布粘性公共事件。
  commoneventSticky(
    'ohos.permission.COMMONEVENT_STICKY',
    '允许应用发布粘性公共事件。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.CONNECT_OBJECTEDITOR_EXTENSION · normal · system_grant · since 24
  ///
  /// 允许应用查询ObjectEditorExtensionAbility信息和拉起ObjectEditorExtensionAbility组件。
  connectObjecteditorExtension(
    'ohos.permission.CONNECT_OBJECTEDITOR_EXTENSION',
    '允许应用查询ObjectEditorExtensionAbility信息和拉起ObjectEditorExtensionAbility组件。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 24,
  ),
  /// ohos.permission.CONTROL_DEVICE · system_basic · manual_settings · since 26
  ///
  /// 允许应用注入输入事件以控制本设备。
  controlDevice(
    'ohos.permission.CONTROL_DEVICE',
    '允许应用注入输入事件以控制本设备。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.manualSettings,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.CRYPTO_EXTENSION_REGISTER · system_basic · system_grant · since 22
  ///
  /// 允许应用注册和注销crypto扩展。
  ///
  /// 变更信息：从API版本24开始，增加支持在平板上申请；从API版本26.0.0开始，增加支持在手机上申请。
  cryptoExtensionRegister(
    'ohos.permission.CRYPTO_EXTENSION_REGISTER',
    '允许应用注册和注销crypto扩展。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 22,
    changeNote: '从API版本24开始，增加支持在平板上申请；从API版本26.0.0开始，增加支持在手机上申请。',
  ),
  /// ohos.permission.CUSTOMIZE_MENU_ICON · normal · system_grant · since 23
  ///
  /// 允许应用在“文件管理”的右键菜单中配置自定义图标。
  customizeMenuIcon(
    'ohos.permission.CUSTOMIZE_MENU_ICON',
    '允许应用在“文件管理”的右键菜单中配置自定义图标。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 23,
  ),
  /// ohos.permission.CUSTOMIZE_SAVE_BUTTON · system_basic · system_grant · since 20
  ///
  /// 允许应用自定义保存控件的图标和文本。
  customizeSaveButton(
    'ohos.permission.CUSTOMIZE_SAVE_BUTTON',
    '允许应用自定义保存控件的图标和文本。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.CUSTOM_SANDBOX · system_basic · system_grant · since 18
  ///
  /// 允许应用将沙箱类型改为动态沙箱。
  customSandbox(
    'ohos.permission.CUSTOM_SANDBOX',
    '允许应用将沙箱类型改为动态沙箱。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
  ),
  /// ohos.permission.CUSTOM_SCREEN_CAPTURE · normal · user_grant · since 14
  ///
  /// 允许应用获取屏幕图像。
  ///
  /// 变更信息：API 14-20，该权限仅支持在平板、PC/2in1设备上申请；从API 21开始，增加支持在手机上申请。
  customScreenCapture(
    'ohos.permission.CUSTOM_SCREEN_CAPTURE',
    '允许应用获取屏幕图像。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 14,
    changeNote: 'API 14-20，该权限仅支持在平板、PC/2in1设备上申请；从API 21开始，增加支持在手机上申请。',
  ),
  /// ohos.permission.CUSTOM_SCREEN_RECORDING · system_basic · manual_settings · since 22
  ///
  /// 允许应用无需弹窗录制屏幕。
  ///
  /// 变更信息：从API版本26.0.0开始，增加支持在TV上申请。
  customScreenRecording(
    'ohos.permission.CUSTOM_SCREEN_RECORDING',
    '允许应用无需弹窗录制屏幕。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.manualSettings,
    category: PermissionCategory.restricted,
    since: 22,
    changeNote: '从API版本26.0.0开始，增加支持在TV上申请。',
  ),
  /// ohos.permission.DCAS_RUN_MODEL · normal · system_grant · since 26
  ///
  /// 允许应用和服务接入端侧模型运行态管理。
  dcasRunModel(
    'ohos.permission.DCAS_RUN_MODEL',
    '允许应用和服务接入端侧模型运行态管理。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.DEFAULT_WEB_BROWSER · system_basic · system_grant · since 26
  ///
  /// 允许应用被设置为用户的默认浏览器。
  defaultWebBrowser(
    'ohos.permission.DEFAULT_WEB_BROWSER',
    '允许应用被设置为用户的默认浏览器。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.DETECT_DEVICE · system_basic · system_grant · since 26
  ///
  /// 允许应用调用智能检测服务获取数据。
  detectDevice(
    'ohos.permission.DETECT_DEVICE',
    '允许应用调用智能检测服务获取数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.DETECT_GESTURE · normal · system_grant · since 20
  ///
  /// 允许应用感知手势操作。
  detectGesture(
    'ohos.permission.DETECT_GESTURE',
    '允许应用感知手势操作。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.DIRECT_CALL · system_basic · user_grant · since 26
  ///
  /// 允许应用一键拨号。
  directCall(
    'ohos.permission.DIRECT_CALL',
    '允许应用一键拨号。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.DISCOVER_BLUETOOTH · normal · system_grant · since 8
  ///
  /// 允许应用配置本地蓝牙，查找远端设备且与之配对连接。
  discoverBluetooth(
    'ohos.permission.DISCOVER_BLUETOOTH',
    '允许应用配置本地蓝牙，查找远端设备且与之配对连接。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.DISTRIBUTED_DATASYNC · normal · user_grant · since 7
  ///
  /// 允许不同设备间的数据交换。
  distributedDatasync(
    'ohos.permission.DISTRIBUTED_DATASYNC',
    '允许不同设备间的数据交换。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.DLP_GET_HIDE_STATUS · system_basic · system_grant · since 18
  ///
  /// 允许应用使用信息隐藏接口，获取信息隐藏状态的能力。
  ///
  /// 变更信息：在API18-19，该权限面向系统应用开放；从API20开始，面向普通应用开放。
  dlpGetHideStatus(
    'ohos.permission.DLP_GET_HIDE_STATUS',
    '允许应用使用信息隐藏接口，获取信息隐藏状态的能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
    changeNote: '在API18-19，该权限面向系统应用开放；从API20开始，面向普通应用开放。',
  ),
  /// ohos.permission.DLP_POLICY_MANAGER · system_basic · system_grant · since 26
  ///
  /// 允许企业普通应用通过数据防泄露能力管理透明加解密策略。
  dlpPolicyManager(
    'ohos.permission.DLP_POLICY_MANAGER',
    '允许企业普通应用通过数据防泄露能力管理透明加解密策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_ACCESS_DLP_FILE · system_core · system_grant · since 20
  ///
  /// 允许设备管理应用生成、解密DLP文件，查询DLP文件策略。
  ///
  /// 变更信息：在API20，该权限面向系统应用开放；从API 21开始，面向MDM应用开放。
  enterpriseAccessDlpFile(
    'ohos.permission.ENTERPRISE_ACCESS_DLP_FILE',
    '允许设备管理应用生成、解密DLP文件，查询DLP文件策略。',
    level: PermissionLevel.systemCore,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
    changeNote: '在API20，该权限面向系统应用开放；从API 21开始，面向MDM应用开放。',
  ),
  /// ohos.permission.ENTERPRISE_ACTIVATE_DEVICE_ADMIN · system_basic · system_grant · since 24
  ///
  /// 允许企业设备管理应用自行完成激活操作。
  enterpriseActivateDeviceAdmin(
    'ohos.permission.ENTERPRISE_ACTIVATE_DEVICE_ADMIN',
    '允许企业设备管理应用自行完成激活操作。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 24,
  ),
  /// ohos.permission.ENTERPRISE_ADMIN_MANAGE · system_basic · system_grant · since 12
  ///
  /// 允许应用管理设备管理应用。
  enterpriseAdminManage(
    'ohos.permission.ENTERPRISE_ADMIN_MANAGE',
    '允许应用管理设备管理应用。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 12,
  ),
  /// ohos.permission.ENTERPRISE_DATA_IDENTIFY_FILE · system_core · system_grant · since 21
  ///
  /// 允许设备管理应用识别文件敏感内容。
  enterpriseDataIdentifyFile(
    'ohos.permission.ENTERPRISE_DATA_IDENTIFY_FILE',
    '允许设备管理应用识别文件敏感内容。',
    level: PermissionLevel.systemCore,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 21,
  ),
  /// ohos.permission.ENTERPRISE_DEACTIVATE_DEVICE_ADMIN · system_basic · system_grant · since 23
  ///
  /// 允许已激活的设备管理应用解除自身的激活状态。
  enterpriseDeactivateDeviceAdmin(
    'ohos.permission.ENTERPRISE_DEACTIVATE_DEVICE_ADMIN',
    '允许已激活的设备管理应用解除自身的激活状态。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 23,
  ),
  /// ohos.permission.ENTERPRISE_ENCRYPT_BLOCK_DEVICE · system_basic · system_grant · since 26
  ///
  /// 允许MDM应用挂载和卸载加密U盘加密区与交换区。
  enterpriseEncryptBlockDevice(
    'ohos.permission.ENTERPRISE_ENCRYPT_BLOCK_DEVICE',
    '允许MDM应用挂载和卸载加密U盘加密区与交换区。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_EXTERNAL_READ · system_basic · system_grant · since 26
  ///
  /// 允许设备管理应用在OOBE阶段拷贝U盘大文件。
  enterpriseExternalRead(
    'ohos.permission.ENTERPRISE_EXTERNAL_READ',
    '允许设备管理应用在OOBE阶段拷贝U盘大文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_FILE_TRANSFER_AUDIT_POLICY_MANAGEMENT · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用管理文件传输的策略和审计信息。
  enterpriseFileTransferAuditPolicyManagement(
    'ohos.permission.ENTERPRISE_FILE_TRANSFER_AUDIT_POLICY_MANAGEMENT',
    '允许设备管理应用管理文件传输的策略和审计信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_GET_ALL_BUNDLE_INFO · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用获取设备所有应用信息。
  enterpriseGetAllBundleInfo(
    'ohos.permission.ENTERPRISE_GET_ALL_BUNDLE_INFO',
    '允许设备管理应用获取设备所有应用信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_GET_DEVICE_INFO · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用获取设备信息。
  enterpriseGetDeviceInfo(
    'ohos.permission.ENTERPRISE_GET_DEVICE_INFO',
    '允许设备管理应用获取设备信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_GET_INSTALLED_BUNDLE_LIST · system_basic · system_grant · since 26
  ///
  /// 允许企业普通应用获取已安装全量应用列表。
  enterpriseGetInstalledBundleList(
    'ohos.permission.ENTERPRISE_GET_INSTALLED_BUNDLE_LIST',
    '允许企业普通应用获取已安装全量应用列表。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_GET_NETWORK_INFO · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用查询网络信息。
  enterpriseGetNetworkInfo(
    'ohos.permission.ENTERPRISE_GET_NETWORK_INFO',
    '允许设备管理应用查询网络信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_GET_SETTINGS · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员查询“设置”应用数据。
  enterpriseGetSettings(
    'ohos.permission.ENTERPRISE_GET_SETTINGS',
    '允许设备管理员查询“设置”应用数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_INSTALL_BUNDLE · system_core · system_grant · since 10
  ///
  /// 允许设备管理应用安装和卸载包。
  enterpriseInstallBundle(
    'ohos.permission.ENTERPRISE_INSTALL_BUNDLE',
    '允许设备管理应用安装和卸载包。',
    level: PermissionLevel.systemCore,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_INTERACT_ACROSS_LOCAL_ACCOUNTS · system_core · system_grant · since 26
  ///
  /// 允许企业设备管理应用进行多用户操作。
  enterpriseInteractAcrossLocalAccounts(
    'ohos.permission.ENTERPRISE_INTERACT_ACROSS_LOCAL_ACCOUNTS',
    '允许企业设备管理应用进行多用户操作。',
    level: PermissionLevel.systemCore,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_LOCK_DEVICE · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用锁定设备。
  enterpriseLockDevice(
    'ohos.permission.ENTERPRISE_LOCK_DEVICE',
    '允许设备管理应用锁定设备。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_APN · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用管理设备APN策略。
  enterpriseManageApn(
    'ohos.permission.ENTERPRISE_MANAGE_APN',
    '允许设备管理应用管理设备APN策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_APPLICATION · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用管理应用策略。
  enterpriseManageApplication(
    'ohos.permission.ENTERPRISE_MANAGE_APPLICATION',
    '允许设备管理应用管理应用策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_BACKUP · system_basic · system_grant · since 26
  ///
  /// 允许应用使用备份还原能力。
  enterpriseManageBackup(
    'ohos.permission.ENTERPRISE_MANAGE_BACKUP',
    '允许应用使用备份还原能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_BLUETOOTH · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用设置和查询蓝牙信息。
  enterpriseManageBluetooth(
    'ohos.permission.ENTERPRISE_MANAGE_BLUETOOTH',
    '允许设备管理应用设置和查询蓝牙信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_CERTIFICATE · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员管理证书。
  enterpriseManageCertificate(
    'ohos.permission.ENTERPRISE_MANAGE_CERTIFICATE',
    '允许设备管理员管理证书。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_DELEGATED_POLICY · system_basic · system_grant · since 14
  ///
  /// 允许设备管理应用委托其他应用设置设备管控策略。
  enterpriseManageDelegatedPolicy(
    'ohos.permission.ENTERPRISE_MANAGE_DELEGATED_POLICY',
    '允许设备管理应用委托其他应用设置设备管控策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 14,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_DEVICE_ADMIN · system_basic · system_grant · since 23
  ///
  /// 允许应用管理其他设备管理应用。
  enterpriseManageDeviceAdmin(
    'ohos.permission.ENTERPRISE_MANAGE_DEVICE_ADMIN',
    '允许应用管理其他设备管理应用。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 23,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_EAP · system_basic · system_grant · since 20
  ///
  /// 允许企业网络安全软件在EAP报文中新增私有信息。
  enterpriseManageEap(
    'ohos.permission.ENTERPRISE_MANAGE_EAP',
    '允许企业网络安全软件在EAP报文中新增私有信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_LOCAL_ACCOUNTS · system_basic · system_grant · since 26
  ///
  /// 允许企业设备管理应用管理本地账号。
  enterpriseManageLocalAccounts(
    'ohos.permission.ENTERPRISE_MANAGE_LOCAL_ACCOUNTS',
    '允许企业设备管理应用管理本地账号。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_LOCAL_PUBLICSPACES · system_basic · system_grant · since 20
  ///
  /// 允许企业应用启用、创建、删除工作空间。
  enterpriseManageLocalPublicspaces(
    'ohos.permission.ENTERPRISE_MANAGE_LOCAL_PUBLICSPACES',
    '允许企业应用启用、创建、删除工作空间。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_LOCATION · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用设置和查询位置信息。
  enterpriseManageLocation(
    'ohos.permission.ENTERPRISE_MANAGE_LOCATION',
    '允许设备管理应用设置和查询位置信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_NETWORK · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员管理网络。
  enterpriseManageNetwork(
    'ohos.permission.ENTERPRISE_MANAGE_NETWORK',
    '允许设备管理员管理网络。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_PRINT · system_basic · system_grant · since 24
  ///
  /// 允许企业应用调用打印管理接口。
  enterpriseManagePrint(
    'ohos.permission.ENTERPRISE_MANAGE_PRINT',
    '允许企业应用调用打印管理接口。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 24,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_RESTRICTIONS · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用管理限制策略。
  enterpriseManageRestrictions(
    'ohos.permission.ENTERPRISE_MANAGE_RESTRICTIONS',
    '允许设备管理应用管理限制策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_SECURITY · system_basic · system_grant · since 11
  ///
  /// 允许设备设置安全管理策略。
  enterpriseManageSecurity(
    'ohos.permission.ENTERPRISE_MANAGE_SECURITY',
    '允许设备设置安全管理策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_SETTINGS · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用管理设置。
  enterpriseManageSettings(
    'ohos.permission.ENTERPRISE_MANAGE_SETTINGS',
    '允许设备管理应用管理设置。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_SET_APP_RUNNING_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用设置应用运行管理策略。
  enterpriseManageSetAppRunningPolicy(
    'ohos.permission.ENTERPRISE_MANAGE_SET_APP_RUNNING_POLICY',
    '允许设备管理应用设置应用运行管理策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_SYSTEM · system_basic · system_grant · since 11
  ///
  /// 允许设备管理系统设置参数策略。
  enterpriseManageSystem(
    'ohos.permission.ENTERPRISE_MANAGE_SYSTEM',
    '允许设备管理系统设置参数策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_TELEPHONY · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用管理设备通话策略。
  enterpriseManageTelephony(
    'ohos.permission.ENTERPRISE_MANAGE_TELEPHONY',
    '允许设备管理应用管理设备通话策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_USB · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员管理USB。
  enterpriseManageUsb(
    'ohos.permission.ENTERPRISE_MANAGE_USB',
    '允许设备管理员管理USB。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_USER_GRANT_PERMISSION · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用设置user_grant类权限策略。
  enterpriseManageUserGrantPermission(
    'ohos.permission.ENTERPRISE_MANAGE_USER_GRANT_PERMISSION',
    '允许设备管理应用设置user_grant类权限策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_MANAGE_WIFI · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用设置和查询WIFI信息。
  enterpriseManageWifi(
    'ohos.permission.ENTERPRISE_MANAGE_WIFI',
    '允许设备管理应用设置和查询WIFI信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_OPERATE_DEVICE · system_basic · system_grant · since 12
  ///
  /// 允许设备管理应用操作设备。
  enterpriseOperateDevice(
    'ohos.permission.ENTERPRISE_OPERATE_DEVICE',
    '允许设备管理应用操作设备。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 12,
  ),
  /// ohos.permission.ENTERPRISE_READ_LOG · system_basic · system_grant · since 23
  ///
  /// 允许设备管理应用收集系统日志。
  enterpriseReadLog(
    'ohos.permission.ENTERPRISE_READ_LOG',
    '允许设备管理应用收集系统日志。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 23,
  ),
  /// ohos.permission.ENTERPRISE_REBOOT · system_basic · system_grant · since 11
  ///
  /// 允许设备管理应用进行关机重启操作。
  enterpriseReboot(
    'ohos.permission.ENTERPRISE_REBOOT',
    '允许设备管理应用进行关机重启操作。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 11,
  ),
  /// ohos.permission.ENTERPRISE_RECOVERY_KEY · system_core · system_grant · since 13
  ///
  /// 允许设备管理应用管理企业级恢复密钥。
  enterpriseRecoveryKey(
    'ohos.permission.ENTERPRISE_RECOVERY_KEY',
    '允许设备管理应用管理企业级恢复密钥。',
    level: PermissionLevel.systemCore,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 13,
  ),
  /// ohos.permission.ENTERPRISE_REQUEST_PUBLISH_FORM · system_basic · system_grant · since 26
  ///
  /// 允许设备管理应用在桌面添加卡片。
  enterpriseRequestPublishForm(
    'ohos.permission.ENTERPRISE_REQUEST_PUBLISH_FORM',
    '允许设备管理应用在桌面添加卡片。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_RESET_DEVICE · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用恢复设备出厂设置。
  enterpriseResetDevice(
    'ohos.permission.ENTERPRISE_RESET_DEVICE',
    '允许设备管理应用恢复设备出厂设置。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_RESTRICT_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员下发和获取限制类策略。
  enterpriseRestrictPolicy(
    'ohos.permission.ENTERPRISE_RESTRICT_POLICY',
    '允许设备管理员下发和获取限制类策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_ACCOUNT_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用设置账户管理策略。
  enterpriseSetAccountPolicy(
    'ohos.permission.ENTERPRISE_SET_ACCOUNT_POLICY',
    '允许设备管理应用设置账户管理策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_BROWSER_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许设备设置/取消浏览器策略。
  enterpriseSetBrowserPolicy(
    'ohos.permission.ENTERPRISE_SET_BROWSER_POLICY',
    '允许设备设置/取消浏览器策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_BUNDLE_INSTALL_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用设置包安装管理策略。
  enterpriseSetBundleInstallPolicy(
    'ohos.permission.ENTERPRISE_SET_BUNDLE_INSTALL_POLICY',
    '允许设备管理应用设置包安装管理策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_DATETIME · system_basic · system_grant · since 9
  ///
  /// 允许设备管理应用设置系统时间。
  enterpriseSetDatetime(
    'ohos.permission.ENTERPRISE_SET_DATETIME',
    '允许设备管理应用设置系统时间。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 9,
  ),
  /// ohos.permission.ENTERPRISE_SET_KIOSK · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用设置Kiosk模式。
  enterpriseSetKiosk(
    'ohos.permission.ENTERPRISE_SET_KIOSK',
    '允许设备管理应用设置Kiosk模式。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_SET_NETWORK · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用设置网络信息。
  enterpriseSetNetwork(
    'ohos.permission.ENTERPRISE_SET_NETWORK',
    '允许设备管理应用设置网络信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_SCREENOFF_TIME · system_basic · system_grant · since 10
  ///
  /// 允许设备管理员设置系统休眠时间。
  enterpriseSetScreenoffTime(
    'ohos.permission.ENTERPRISE_SET_SCREENOFF_TIME',
    '允许设备管理员设置系统休眠时间。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_SET_USER_RESTRICTION · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用限制用户修改系统设置。
  enterpriseSetUserRestriction(
    'ohos.permission.ENTERPRISE_SET_USER_RESTRICTION',
    '允许设备管理应用限制用户修改系统设置。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_SET_WALLPAPER · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用设置壁纸。
  enterpriseSetWallpaper(
    'ohos.permission.ENTERPRISE_SET_WALLPAPER',
    '允许设备管理应用设置壁纸。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.ENTERPRISE_SET_WIFI · system_basic · system_grant · since 10
  ///
  /// 允许设备管理应用设置和查询WiFi信息。
  enterpriseSetWifi(
    'ohos.permission.ENTERPRISE_SET_WIFI',
    '允许设备管理应用设置和查询WiFi信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 10,
  ),
  /// ohos.permission.ENTERPRISE_START_ABILITIES · system_basic · system_grant · since 23
  ///
  /// 允许设备管理应用访问其他组件。
  enterpriseStartAbilities(
    'ohos.permission.ENTERPRISE_START_ABILITIES',
    '允许设备管理应用访问其他组件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 23,
  ),
  /// ohos.permission.ENTERPRISE_SUBSCRIBE_MANAGED_EVENT · system_basic · system_grant · since 9
  ///
  /// 允许设备管理应用订阅管理事件。
  enterpriseSubscribeManagedEvent(
    'ohos.permission.ENTERPRISE_SUBSCRIBE_MANAGED_EVENT',
    '允许设备管理应用订阅管理事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 9,
  ),
  /// ohos.permission.ENTERPRISE_VPN · system_basic · system_grant · since 26
  ///
  /// 允许设备管理应用默认拥有VPN接入权限。
  enterpriseVpn(
    'ohos.permission.ENTERPRISE_VPN',
    '允许设备管理应用默认拥有VPN接入权限。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 26,
  ),
  /// ohos.permission.ENTERPRISE_WORKSPACES_EVENT_SUBSCRIBE · system_basic · system_grant · since 20
  ///
  /// 允许企业应用订阅企业数字空间相关事件。
  enterpriseWorkspacesEventSubscribe(
    'ohos.permission.ENTERPRISE_WORKSPACES_EVENT_SUBSCRIBE',
    '允许企业应用订阅企业数字空间相关事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.EXEC_PUBLIC_CLI_TOOL · normal · system_grant · since 26
  ///
  /// 允许应用执行可用的CLI工具。
  execPublicCliTool(
    'ohos.permission.EXEC_PUBLIC_CLI_TOOL',
    '允许应用执行可用的CLI工具。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.FILE_ACCESS_PERSIST · normal · system_grant · since 11
  ///
  /// 允许应用支持持久化访问文件Uri。
  ///
  /// 变更信息：在API 11，权限等级为system_basic；从API 12开始，权限等级变更为normal，向普通应用开放。
  fileAccessPersist(
    'ohos.permission.FILE_ACCESS_PERSIST',
    '允许应用支持持久化访问文件Uri。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 11,
    changeNote: '在API 11，权限等级为system_basic；从API 12开始，权限等级变更为normal，向普通应用开放。',
  ),
  /// ohos.permission.FILE_GUARD_FILE_WRITE · system_basic · system_grant · since 20
  ///
  /// 允许企业应用修改文件。
  fileGuardFileWrite(
    'ohos.permission.FILE_GUARD_FILE_WRITE',
    '允许企业应用修改文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.FILE_GUARD_MANAGER · system_basic · system_grant · since 10
  ///
  /// 允许应用进行公共目录扫描及设置文件扩展属性。
  ///
  /// 变更信息：API 10-14时，其权限级别为system_core，仅面向MDM应用开放；从API 14开始，权限级别变更为system_basic，开放范围变更为企业普通应用。
  fileGuardManager(
    'ohos.permission.FILE_GUARD_MANAGER',
    '允许应用进行公共目录扫描及设置文件扩展属性。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 10,
    changeNote: 'API 10-14时，其权限级别为system_core，仅面向MDM应用开放；从API 14开始，权限级别变更为system_basic，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.FLOAT_VIEW · system_basic · user_grant · since 26
  ///
  /// 允许应用使用闪控窗的能力。
  floatView(
    'ohos.permission.FLOAT_VIEW',
    '允许应用使用闪控窗的能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.GET_ABILITY_INFO · system_basic · system_grant · since 20
  ///
  /// 允许应用根据URI或者FileType查询Ability信息。
  getAbilityInfo(
    'ohos.permission.GET_ABILITY_INFO',
    '允许应用根据URI或者FileType查询Ability信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.GET_ALL_BUNDLE_INFO · system_basic · user_grant · since 26
  ///
  /// 允许应用获取设备已安装的应用列表。
  getAllBundleInfo(
    'ohos.permission.GET_ALL_BUNDLE_INFO',
    '允许应用获取设备已安装的应用列表。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.GET_BUNDLE_INFO · normal · system_grant · since 7
  ///
  /// 允许查询应用的基本信息。
  getBundleInfo(
    'ohos.permission.GET_BUNDLE_INFO',
    '允许查询应用的基本信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.GET_BUNDLE_INFO_PRIVILEGED · system_basic · system_grant · since 7
  ///
  /// 允许查询应用的基本信息和其他敏感信息。
  ///
  /// 变更信息：API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。
  getBundleInfoPrivileged(
    'ohos.permission.GET_BUNDLE_INFO_PRIVILEGED',
    '允许查询应用的基本信息和其他敏感信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 7,
    changeNote: 'API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.GET_CALL_TRANSFER_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用查询呼叫转移状态。
  getCallTransferInfo(
    'ohos.permission.GET_CALL_TRANSFER_INFO',
    '允许应用查询呼叫转移状态。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.GET_DOMAIN_ACCOUNTS · system_basic · system_grant · since 10
  ///
  /// 允许应用查询域账号信息。
  ///
  /// 变更信息：API 10-13该权限仅向系统应用开放；从API 14开始，开放范围变更为企业普通应用。
  getDomainAccounts(
    'ohos.permission.GET_DOMAIN_ACCOUNTS',
    '允许应用查询域账号信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 10,
    changeNote: 'API 10-13该权限仅向系统应用开放；从API 14开始，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.GET_DOMAIN_ACCOUNT_SERVER_CONFIGS · system_basic · system_grant · since 18
  ///
  /// 允许应用获取域账号服务器配置。
  getDomainAccountServerConfigs(
    'ohos.permission.GET_DOMAIN_ACCOUNT_SERVER_CONFIGS',
    '允许应用获取域账号服务器配置。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.GET_DONOTDISTURB_STATE · normal · system_grant · since 23
  ///
  /// 允许应用获取系统的免打扰状态。
  getDonotdisturbState(
    'ohos.permission.GET_DONOTDISTURB_STATE',
    '允许应用获取系统的免打扰状态。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 23,
  ),
  /// ohos.permission.GET_ENTERPRISE_CONFIG · normal · system_grant · since 20
  ///
  /// 允许应用获取行业定制配置文件。
  getEnterpriseConfig(
    'ohos.permission.GET_ENTERPRISE_CONFIG',
    '允许应用获取行业定制配置文件。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.GET_ETHERNET_LOCAL_MAC · system_basic · system_grant · since 13
  ///
  /// 允许应用查询以太网当前MAC地址。
  ///
  /// 变更信息：API 13，该权限仅面向MDM应用开放；从API 14开始，开放范围从MDM应用变更为企业普通应用；从API 16开始，在PC/2in1设备上面向普通应用开放，在其余设备上仍仅面向系统应用开放。
  getEthernetLocalMac(
    'ohos.permission.GET_ETHERNET_LOCAL_MAC',
    '允许应用查询以太网当前MAC地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 13,
    changeNote: 'API 13，该权限仅面向MDM应用开放；从API 14开始，开放范围从MDM应用变更为企业普通应用；从API 16开始，在PC/2in1设备上面向普通应用开放，在其余设备上仍仅面向系统应用开放。',
  ),
  /// ohos.permission.GET_FILE_ICON · normal · system_grant · since 17
  ///
  /// 允许应用获取指定类型文件的文件图标。
  getFileIcon(
    'ohos.permission.GET_FILE_ICON',
    '允许应用获取指定类型文件的文件图标。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 17,
  ),
  /// ohos.permission.GET_IP_MAC_INFO · system_basic · system_grant · since 22
  ///
  /// 允许应用获取网络设备的IP和MAC地址。
  getIpMacInfo(
    'ohos.permission.GET_IP_MAC_INFO',
    '允许应用获取网络设备的IP和MAC地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 22,
  ),
  /// ohos.permission.GET_LOCAL_ACCOUNT_IDENTIFIERS · system_basic · system_grant · since 26
  ///
  /// 允许应用查询指定或所有本地账号的身份标识（如名称、ID）。
  getLocalAccountIdentifiers(
    'ohos.permission.GET_LOCAL_ACCOUNT_IDENTIFIERS',
    '允许应用查询指定或所有本地账号的身份标识（如名称、ID）。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.GET_NETWORK_INFO · normal · system_grant · since 8
  ///
  /// 允许应用获取数据网络信息。
  getNetworkInfo(
    'ohos.permission.GET_NETWORK_INFO',
    '允许应用获取数据网络信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.GET_NETWORK_STATS · system_basic · system_grant · since 10
  ///
  /// 允许应用查询其他应用的流量数据。
  ///
  /// 变更信息：API 10-11，是否支持证书授权为false；从API 12开始，变更为true。对于API版本10-24，权限的开放范围为系统应用；从API版本26.0.0开始，开放范围变更为普通应用。
  getNetworkStats(
    'ohos.permission.GET_NETWORK_STATS',
    '允许应用查询其他应用的流量数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 10,
    changeNote: 'API 10-11，是否支持证书授权为false；从API 12开始，变更为true。对于API版本10-24，权限的开放范围为系统应用；从API版本26.0.0开始，开放范围变更为普通应用。',
  ),
  /// ohos.permission.GET_NET_FIREWALL · system_basic · system_grant · since 12
  ///
  /// 允许系统应用查询防火墙规则和查询防火墙拦截记录。
  ///
  /// 变更信息：API 12-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。
  getNetFirewall(
    'ohos.permission.GET_NET_FIREWALL',
    '允许系统应用查询防火墙规则和查询防火墙拦截记录。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 12,
    changeNote: 'API 12-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.GET_RUNNING_INFO · system_basic · system_grant · since 7
  ///
  /// 允许应用获取运行态信息。
  ///
  /// 变更信息：API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。
  getRunningInfo(
    'ohos.permission.GET_RUNNING_INFO',
    '允许应用获取运行态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 7,
    changeNote: 'API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.GET_SIGNATURE_INFO · system_basic · system_grant · since 18
  ///
  /// 允许应用获取应用包的签名信息。
  getSignatureInfo(
    'ohos.permission.GET_SIGNATURE_INFO',
    '允许应用获取应用包的签名信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.GET_STORAGE_VOLUME_INFO · normal · system_grant · since 26
  ///
  /// 允许应用查询存储设备基础属性信息。
  getStorageVolumeInfo(
    'ohos.permission.GET_STORAGE_VOLUME_INFO',
    '允许应用查询存储设备基础属性信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.GET_WIFI_CONFIG · system_basic · system_grant · since 8
  ///
  /// 允许应用获取Wi-Fi的配置信息。
  ///
  /// 变更信息：API 8-14该权限仅向系统应用开放；从API 15开始，开放范围从系统应用变更为企业普通应用。
  getWifiConfig(
    'ohos.permission.GET_WIFI_CONFIG',
    '允许应用获取Wi-Fi的配置信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 8,
    changeNote: 'API 8-14该权限仅向系统应用开放；从API 15开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.GET_WIFI_INFO · normal · system_grant · since 8
  ///
  /// 允许应用获取Wi-Fi信息和使用P2P能力。
  ///
  /// 变更信息：从API 22开始，获取该权限后，增加支持P2P能力的使用。
  getWifiInfo(
    'ohos.permission.GET_WIFI_INFO',
    '允许应用获取Wi-Fi信息和使用P2P能力。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
    changeNote: '从API 22开始，获取该权限后，增加支持P2P能力的使用。',
  ),
  /// ohos.permission.GET_WIFI_LOCAL_MAC · system_basic · system_grant · since 8
  ///
  /// 允许应用获取本机的Wi-Fi设备的MAC地址。
  ///
  /// 变更信息：API 8-15该权限仅向系统应用开放；从API 16开始，在PC/2in1设备上面向普通应用开放，在其余设备上仍仅面向系统应用开放。
  getWifiLocalMac(
    'ohos.permission.GET_WIFI_LOCAL_MAC',
    '允许应用获取本机的Wi-Fi设备的MAC地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 8,
    changeNote: 'API 8-15该权限仅向系统应用开放；从API 16开始，在PC/2in1设备上面向普通应用开放，在其余设备上仍仅面向系统应用开放。',
  ),
  /// ohos.permission.GET_WIFI_PEERS_MAC · system_basic · system_grant · since 8
  ///
  /// 允许应用获取对端Wi-Fi设备的MAC地址。
  ///
  /// 变更信息：API 8-13，权限等级为system_core；从API 14开始，权限等级变更为system_basic，向普通应用开放。
  getWifiPeersMac(
    'ohos.permission.GET_WIFI_PEERS_MAC',
    '允许应用获取对端Wi-Fi设备的MAC地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 8,
    changeNote: 'API 8-13，权限等级为system_core；从API 14开始，权限等级变更为system_basic，向普通应用开放。',
  ),
  /// ohos.permission.GYROSCOPE · normal · system_grant · since 7
  ///
  /// 允许应用读取陀螺仪传感器的数据。
  gyroscope(
    'ohos.permission.GYROSCOPE',
    '允许应用读取陀螺仪传感器的数据。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.HDR_BRIGHTNESS · normal · system_grant · since 24
  ///
  /// 允许应用使用HDR提亮能力。
  hdrBrightness(
    'ohos.permission.HDR_BRIGHTNESS',
    '允许应用使用HDR提亮能力。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 24,
  ),
  /// ohos.permission.HOOK_KEY_EVENT · system_basic · manual_settings · since 21
  ///
  /// 允许应用拦截键盘输入事件。
  hookKeyEvent(
    'ohos.permission.HOOK_KEY_EVENT',
    '允许应用拦截键盘输入事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.manualSettings,
    category: PermissionCategory.restricted,
    since: 21,
  ),
  /// ohos.permission.INHERIT_PARENT_PERMISSION · normal · system_grant · since 23
  ///
  /// 允许子进程继承父进程的权限。
  inheritParentPermission(
    'ohos.permission.INHERIT_PARENT_PERMISSION',
    '允许子进程继承父进程的权限。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 23,
  ),
  /// ohos.permission.INPUT_DEVICE_CONFIGURATOR · system_basic · system_grant · since 24
  ///
  /// 允许应用绑定输入设备与显示屏幕。
  inputDeviceConfigurator(
    'ohos.permission.INPUT_DEVICE_CONFIGURATOR',
    '允许应用绑定输入设备与显示屏幕。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.INPUT_KEYBOARD_CONTROLLER · normal · system_grant · since 15
  ///
  /// 允许应用设置键盘功能键状态。
  inputKeyboardController(
    'ohos.permission.INPUT_KEYBOARD_CONTROLLER',
    '允许应用设置键盘功能键状态。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 15,
  ),
  /// ohos.permission.INPUT_MONITORING · system_basic · system_grant · since 7
  ///
  /// 允许应用监听输入事件。
  ///
  /// 变更信息：API 7-11，权限等级为system_core；从API 12开始，权限等级变更为system_basic，向普通应用开放。
  inputMonitoring(
    'ohos.permission.INPUT_MONITORING',
    '允许应用监听输入事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 7,
    changeNote: 'API 7-11，权限等级为system_core；从API 12开始，权限等级变更为system_basic，向普通应用开放。',
  ),
  /// ohos.permission.INTERACT_ACROSS_LOCAL_ACCOUNTS · system_basic · system_grant · since 7
  ///
  /// 允许应用跨系统本地账号交互。
  ///
  /// 变更信息：API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。
  interactAcrossLocalAccounts(
    'ohos.permission.INTERACT_ACROSS_LOCAL_ACCOUNTS',
    '允许应用跨系统本地账号交互。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 7,
    changeNote: 'API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.INTERCEPT_INPUT_EVENT · system_basic · system_grant · since 11
  ///
  /// 允许应用拦截输入事件。
  ///
  /// 变更信息：API 11，权限等级为system_core；从API 12开始，权限等级变更为system_basic，向普通应用开放。从API 26.0.0开始，该权限支持在全设备上申请。
  interceptInputEvent(
    'ohos.permission.INTERCEPT_INPUT_EVENT',
    '允许应用拦截输入事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 11,
    changeNote: 'API 11，权限等级为system_core；从API 12开始，权限等级变更为system_basic，向普通应用开放。从API 26.0.0开始，该权限支持在全设备上申请。',
  ),
  /// ohos.permission.INTERNET · normal · system_grant · since 9
  ///
  /// 允许使用Internet网络。
  internet(
    'ohos.permission.INTERNET',
    '允许使用Internet网络。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 9,
  ),
  /// ohos.permission.KEEP_BACKGROUND_RUNNING · normal · system_grant · since 8
  ///
  /// 允许Service Ability在后台持续运行。
  keepBackgroundRunning(
    'ohos.permission.KEEP_BACKGROUND_RUNNING',
    '允许Service Ability在后台持续运行。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.KEEP_BACKGROUND_RUNNING_SPECIAL_SCENARIO · system_basic · system_grant · since 24
  ///
  /// 允许应用申请特殊类型长时任务。
  keepBackgroundRunningSpecialScenario(
    'ohos.permission.KEEP_BACKGROUND_RUNNING_SPECIAL_SCENARIO',
    '允许应用申请特殊类型长时任务。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.KEEP_BACKGROUND_RUNNING_SYSTEM · system_basic · system_grant · since 20
  ///
  /// 允许应用申请特殊类型长时任务，如在手机上申请计算任务类型的长时任务。
  keepBackgroundRunningSystem(
    'ohos.permission.KEEP_BACKGROUND_RUNNING_SYSTEM',
    '允许应用申请特殊类型长时任务，如在手机上申请计算任务类型的长时任务。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.KILL_APP_PROCESSES · system_basic · system_grant · since 12
  ///
  /// 允许系统应用结束其他应用进程。
  ///
  /// 变更信息：API 12-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。
  killAppProcesses(
    'ohos.permission.KILL_APP_PROCESSES',
    '允许系统应用结束其他应用进程。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 12,
    changeNote: 'API 12-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.KNOCK_COLLABORATION · system_basic · system_grant · since 26
  ///
  /// 允许应用通过碰一碰的形式连接指定设备并实现信息交互和应用互动。
  knockCollaboration(
    'ohos.permission.KNOCK_COLLABORATION',
    '允许应用通过碰一碰的形式连接指定设备并实现信息交互和应用互动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.LINKTURBO · system_basic · system_grant · since 20
  ///
  /// 允许应用使用多网并发等网络加速能力。
  linkturbo(
    'ohos.permission.LINKTURBO',
    '允许应用使用多网并发等网络加速能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.LOCAL_DEBUG_OTHER_APPS · system_basic · system_grant · since 26
  ///
  /// 允许应用在开发者模式下且本地调试时使用aa工具以调试应用。
  localDebugOtherApps(
    'ohos.permission.LOCAL_DEBUG_OTHER_APPS',
    '允许应用在开发者模式下且本地调试时使用aa工具以调试应用。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.LOCATION · normal · user_grant · since 7
  ///
  /// 允许应用获取设备位置信息。
  location(
    'ohos.permission.LOCATION',
    '允许应用获取设备位置信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.LOCATION_IN_BACKGROUND · normal · user_grant · since 7
  ///
  /// 允许应用在后台运行时获取设备位置信息。
  locationInBackground(
    'ohos.permission.LOCATION_IN_BACKGROUND',
    '允许应用在后台运行时获取设备位置信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.LOCK_WINDOW_CURSOR · normal · system_grant · since 22
  ///
  /// 允许应用在窗口获焦时锁定鼠标光标。
  lockWindowCursor(
    'ohos.permission.LOCK_WINDOW_CURSOR',
    '允许应用在窗口获焦时锁定鼠标光标。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 22,
  ),
  /// ohos.permission.MANAGE_ANTIVIRUS · system_basic · system_grant · since 20
  ///
  /// 允许企业应用管理防病毒软件。
  manageAntivirus(
    'ohos.permission.MANAGE_ANTIVIRUS',
    '允许企业应用管理防病毒软件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.MANAGE_APN_SETTING · system_basic · system_grant · since 16
  ///
  /// 允许应用读取或设置APN信息。
  manageApnSetting(
    'ohos.permission.MANAGE_APN_SETTING',
    '允许应用读取或设置APN信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 16,
  ),
  /// ohos.permission.MANAGE_AUDIO_ACCESSORY · system_basic · system_grant · since 26
  ///
  /// 允许应用注册音频配件到系统。
  manageAudioAccessory(
    'ohos.permission.MANAGE_AUDIO_ACCESSORY',
    '允许应用注册音频配件到系统。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.MANAGE_BLUETOOTH_ADVERTISER_NAME · system_basic · system_grant · since 23
  ///
  /// 允许应用自定义BLE广播名称。
  manageBluetoothAdvertiserName(
    'ohos.permission.MANAGE_BLUETOOTH_ADVERTISER_NAME',
    '允许应用自定义BLE广播名称。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 23,
  ),
  /// ohos.permission.MANAGE_CALL_FOR_DEVICES · system_basic · system_grant · since 23
  ///
  /// 允许应用管理通话状态。如获取来电号码、接听、拒接、挂断等。
  manageCallForDevices(
    'ohos.permission.MANAGE_CALL_FOR_DEVICES',
    '允许应用管理通话状态。如获取来电号码、接听、拒接、挂断等。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 23,
  ),
  /// ohos.permission.MANAGE_DOMAIN_ACCOUNTS · system_basic · system_grant · since 18
  ///
  /// 允许应用管理域账号。
  manageDomainAccounts(
    'ohos.permission.MANAGE_DOMAIN_ACCOUNTS',
    '允许应用管理域账号。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.MANAGE_DOMAIN_ACCOUNT_SERVER_CONFIGS · system_basic · system_grant · since 18
  ///
  /// 允许应用管理域账号服务器配置。
  manageDomainAccountServerConfigs(
    'ohos.permission.MANAGE_DOMAIN_ACCOUNT_SERVER_CONFIGS',
    '允许应用管理域账号服务器配置。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.MANAGE_ENTERPRISE_WIFI_CONNECTION · system_basic · system_grant · since 15
  ///
  /// 允许应用管理Wi-Fi的连接。
  manageEnterpriseWifiConnection(
    'ohos.permission.MANAGE_ENTERPRISE_WIFI_CONNECTION',
    '允许应用管理Wi-Fi的连接。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 15,
  ),
  /// ohos.permission.MANAGE_INPUT_INFRARED_EMITTER · normal · system_grant · since 12
  ///
  /// 允许应用使用红外接口。
  ///
  /// 变更信息：在API 12-15，权限的开放范围为系统应用；从API 16开始，开放范围变更为普通应用。
  manageInputInfraredEmitter(
    'ohos.permission.MANAGE_INPUT_INFRARED_EMITTER',
    '允许应用使用红外接口。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 12,
    changeNote: '在API 12-15，权限的开放范围为系统应用；从API 16开始，开放范围变更为普通应用。',
  ),
  /// ohos.permission.MANAGE_MEDIA_RESOURCES_FOR_PUBLIC · system_basic · system_grant · since 23
  ///
  /// 允许应用获取和管理当前设备正在播放的媒体资源。
  manageMediaResourcesForPublic(
    'ohos.permission.MANAGE_MEDIA_RESOURCES_FOR_PUBLIC',
    '允许应用获取和管理当前设备正在播放的媒体资源。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 23,
  ),
  /// ohos.permission.MANAGE_NET_FIREWALL · system_basic · system_grant · since 12
  ///
  /// 允许系统应用配置防火墙规则。
  ///
  /// 变更信息：API 12-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。
  manageNetFirewall(
    'ohos.permission.MANAGE_NET_FIREWALL',
    '允许系统应用配置防火墙规则。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 12,
    changeNote: 'API 12-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.MANAGE_PASTEBOARD_APP_SHARE_OPTION · system_basic · system_grant · since 14
  ///
  /// 允许应用设置或移除剪贴板数据的可粘贴范围。
  managePasteboardAppShareOption(
    'ohos.permission.MANAGE_PASTEBOARD_APP_SHARE_OPTION',
    '允许应用设置或移除剪贴板数据的可粘贴范围。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 14,
  ),
  /// ohos.permission.MANAGE_PREINSTALLED_ANTIVIRUS · system_basic · system_grant · since 20
  ///
  /// 允许设备管理应用管理系统预装的防病毒软件。
  managePreinstalledAntivirus(
    'ohos.permission.MANAGE_PREINSTALLED_ANTIVIRUS',
    '允许设备管理应用管理系统预装的防病毒软件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 20,
  ),
  /// ohos.permission.MANAGE_RECENT_SNAPSHOT · system_basic · system_grant · since 26
  ///
  /// 允许应用设置在多任务中和Dock栏悬停显示的预览图。
  manageRecentSnapshot(
    'ohos.permission.MANAGE_RECENT_SNAPSHOT',
    '允许应用设置在多任务中和Dock栏悬停显示的预览图。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.MANAGE_SANDBOX_BUNDLE · system_basic · system_grant · since 26
  ///
  /// 允许应用管理沙箱应用。
  manageSandboxBundle(
    'ohos.permission.MANAGE_SANDBOX_BUNDLE',
    '允许应用管理沙箱应用。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.MANAGE_SCREEN_TIME_GUARD · system_basic · system_grant · since 20
  ///
  /// 允许应用调用屏幕时间守护相关接口，进行屏幕使用限制、应用访问控制、管控使用时间等操作。
  manageScreenTimeGuard(
    'ohos.permission.MANAGE_SCREEN_TIME_GUARD',
    '允许应用调用屏幕时间守护相关接口，进行屏幕使用限制、应用访问控制、管控使用时间等操作。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.MANAGE_SKILL · system_basic · system_grant · since 26
  ///
  /// 允许应用使用skill的能力。
  manageSkill(
    'ohos.permission.MANAGE_SKILL',
    '允许应用使用skill的能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.MANAGE_UDMF_APP_SHARE_OPTION · system_basic · system_grant · since 14
  ///
  /// 允许应用设置或移除其使用UDMF支持的数据分享范围。
  manageUdmfAppShareOption(
    'ohos.permission.MANAGE_UDMF_APP_SHARE_OPTION',
    '允许应用设置或移除其使用UDMF支持的数据分享范围。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 14,
  ),
  /// ohos.permission.MEDIA_LOCATION · normal · user_grant · since 7
  ///
  /// 允许应用访问用户媒体文件中的地理位置信息。
  mediaLocation(
    'ohos.permission.MEDIA_LOCATION',
    '允许应用访问用户媒体文件中的地理位置信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.MICROPHONE · normal · user_grant · since 8
  ///
  /// 允许应用使用麦克风。
  microphone(
    'ohos.permission.MICROPHONE',
    '允许应用使用麦克风。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 8,
  ),
  /// ohos.permission.NDK_START_SELF_UI_ABILITY · normal · system_grant · since 15
  ///
  /// 允许应用通过C API启动同应用的UIAbility。
  ndkStartSelfUiAbility(
    'ohos.permission.NDK_START_SELF_UI_ABILITY',
    '允许应用通过C API启动同应用的UIAbility。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 15,
  ),
  /// ohos.permission.NFC_CARD_EMULATION · normal · system_grant · since 8
  ///
  /// 允许应用实现卡模拟功能。
  nfcCardEmulation(
    'ohos.permission.NFC_CARD_EMULATION',
    '允许应用实现卡模拟功能。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.NFC_TAG · normal · system_grant · since 7
  ///
  /// 允许应用读写Tag卡片。
  nfcTag(
    'ohos.permission.NFC_TAG',
    '允许应用读写Tag卡片。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.PERSISTENT_BLUETOOTH_PEERS_MAC · system_basic · system_grant · since 16
  ///
  /// 允许应用固化对端蓝牙设备MAC对应的虚拟地址。
  persistentBluetoothPeersMac(
    'ohos.permission.PERSISTENT_BLUETOOTH_PEERS_MAC',
    '允许应用固化对端蓝牙设备MAC对应的虚拟地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 16,
  ),
  /// ohos.permission.PERSONAL_MANAGE_RESTRICTIONS · system_basic · system_grant · since 15
  ///
  /// 允许设备管理应用管理个人设备限制策略。
  personalManageRestrictions(
    'ohos.permission.PERSONAL_MANAGE_RESTRICTIONS',
    '允许设备管理应用管理个人设备限制策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.PRELOAD_FILE · system_basic · system_grant · since 15
  ///
  /// 允许应用预加载文件以提升文件打开速度。
  ///
  /// 变更信息：从API版本26.0.0开始，增加支持在平板上申请。
  preloadFile(
    'ohos.permission.PRELOAD_FILE',
    '允许应用预加载文件以提升文件打开速度。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
    changeNote: '从API版本26.0.0开始，增加支持在平板上申请。',
  ),
  /// ohos.permission.PREPARE_APP_TERMINATE · normal · system_grant · since 10
  ///
  /// 允许应用关闭前执行自定义的预关闭动作。
  prepareAppTerminate(
    'ohos.permission.PREPARE_APP_TERMINATE',
    '允许应用关闭前执行自定义的预关闭动作。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 10,
  ),
  /// ohos.permission.PRINT · normal · system_grant · since 10
  ///
  /// 允许应用获取打印框架的能力。
  print(
    'ohos.permission.PRINT',
    '允许应用获取打印框架的能力。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 10,
  ),
  /// ohos.permission.PRINTER_DRIVER · system_basic · system_grant · since 24
  ///
  /// 允许应用管理打印系统。
  printerDriver(
    'ohos.permission.PRINTER_DRIVER',
    '允许应用管理打印系统。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.PRIVACY_WINDOW · normal · system_grant · since 9
  ///
  /// 允许应用将窗口设置为隐私窗口，禁止截屏录屏。
  ///
  /// 变更信息：API 9-10，权限级别为system_basic；从API 11开始，变更为normal。
  privacyWindow(
    'ohos.permission.PRIVACY_WINDOW',
    '允许应用将窗口设置为隐私窗口，禁止截屏录屏。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 9,
    changeNote: 'API 9-10，权限级别为system_basic；从API 11开始，变更为normal。',
  ),
  /// ohos.permission.PROTECT_SCREEN_LOCK_DATA · normal · system_grant · since 12
  ///
  /// 允许应用在锁屏后保护本应用敏感数据不被访问。
  protectScreenLockData(
    'ohos.permission.PROTECT_SCREEN_LOCK_DATA',
    '允许应用在锁屏后保护本应用敏感数据不被访问。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 12,
  ),
  /// ohos.permission.PUBLISH_AGENT_REMINDER · normal · system_grant · since 7
  ///
  /// 允许该应用使用后台代理提醒。
  publishAgentReminder(
    'ohos.permission.PUBLISH_AGENT_REMINDER',
    '允许该应用使用后台代理提醒。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.QUERY_AUDIT_EVENT · system_basic · system_grant · since 12
  ///
  /// 允许企业安全类应用查询安全审计事件。
  ///
  /// 变更信息：API 12-13该权限仅面向MDM应用开放；从API 14开始，开放范围从MDM应用变更为企业普通应用。
  queryAuditEvent(
    'ohos.permission.QUERY_AUDIT_EVENT',
    '允许企业安全类应用查询安全审计事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 12,
    changeNote: 'API 12-13该权限仅面向MDM应用开放；从API 14开始，开放范围从MDM应用变更为企业普通应用。',
  ),
  /// ohos.permission.QUERY_LOCAL_WORKSPACES · system_basic · system_grant · since 20
  ///
  /// 允许企业普通应用查询工作空间和不允许删除的空间列表。
  queryLocalWorkspaces(
    'ohos.permission.QUERY_LOCAL_WORKSPACES',
    '允许企业普通应用查询工作空间和不允许删除的空间列表。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.QUERY_PUBLIC_CLI_TOOL · normal · system_grant · since 26
  ///
  /// 允许应用查询可用的CLI工具。
  queryPublicCliTool(
    'ohos.permission.QUERY_PUBLIC_CLI_TOOL',
    '允许应用查询可用的CLI工具。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.QUERY_VOLUME_ENCRYPTION_STATUS · normal · system_grant · since 26
  ///
  /// 允许应用查询卷加解密状态。
  queryVolumeEncryptionStatus(
    'ohos.permission.QUERY_VOLUME_ENCRYPTION_STATUS',
    '允许应用查询卷加解密状态。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.READ_ACCOUNT_LOGIN_STATE · normal · system_grant · since 12
  ///
  /// 允许应用读取用户账号的登录状态。
  readAccountLoginState(
    'ohos.permission.READ_ACCOUNT_LOGIN_STATE',
    '允许应用读取用户账号的登录状态。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 12,
  ),
  /// ohos.permission.READ_AUDIO · system_basic · user_grant · since 9
  ///
  /// 允许读取用户公共目录的音频文件。
  readAudio(
    'ohos.permission.READ_AUDIO',
    '允许读取用户公共目录的音频文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
  ),
  /// ohos.permission.READ_CALENDAR · normal · user_grant · since 8
  ///
  /// 允许应用读取日历信息。
  readCalendar(
    'ohos.permission.READ_CALENDAR',
    '允许应用读取日历信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 8,
  ),
  /// ohos.permission.READ_CLOUD_SYNC_CONFIG · normal · system_grant · since 11
  ///
  /// 允许接入云空间的应用查询应用云同步相关配置信息。
  readCloudSyncConfig(
    'ohos.permission.READ_CLOUD_SYNC_CONFIG',
    '允许接入云空间的应用查询应用云同步相关配置信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 11,
  ),
  /// ohos.permission.READ_CONTACTS · system_basic · user_grant · since 8
  ///
  /// 允许应用读取联系人数据。
  readContacts(
    'ohos.permission.READ_CONTACTS',
    '允许应用读取联系人数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 8,
  ),
  /// ohos.permission.READ_HEALTH_DATA · normal · user_grant · since 7
  ///
  /// 允许应用读取用户的健康数据，如心率数据等。
  readHealthData(
    'ohos.permission.READ_HEALTH_DATA',
    '允许应用读取用户的健康数据，如心率数据等。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.READ_IMAGEVIDEO · system_basic · user_grant · since 9
  ///
  /// 允许读取用户本地公共目录的图片或视频文件。
  ///
  /// 变更信息：在API版本9-24，申请该权限可访问云上和本地图片或视频文件；从API版本26.0.0开始，申请该权限仅能读取用户本地公共目录的图片或视频文件。
  readImagevideo(
    'ohos.permission.READ_IMAGEVIDEO',
    '允许读取用户本地公共目录的图片或视频文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
    changeNote: '在API版本9-24，申请该权限可访问云上和本地图片或视频文件；从API版本26.0.0开始，申请该权限仅能读取用户本地公共目录的图片或视频文件。',
  ),
  /// ohos.permission.READ_LOCAL_DEVICE_NAME · system_basic · system_grant · since 20
  ///
  /// 允许应用获取本机的设备显示名。
  readLocalDeviceName(
    'ohos.permission.READ_LOCAL_DEVICE_NAME',
    '允许应用获取本机的设备显示名。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.READ_MEDIA · normal · user_grant · since 7
  ///
  /// 允许应用读取用户外部存储中的媒体文件信息。
  readMedia(
    'ohos.permission.READ_MEDIA',
    '允许应用读取用户外部存储中的媒体文件信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.READ_PASTEBOARD · system_basic · user_grant · since 11
  ///
  /// 允许应用读取剪贴板。
  readPasteboard(
    'ohos.permission.READ_PASTEBOARD',
    '允许应用读取剪贴板。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 11,
  ),
  /// ohos.permission.READ_WHOLE_CALENDAR · system_basic · user_grant · since 9
  ///
  /// 允许应用读取所有的日历信息。
  ///
  /// 变更信息：在API 9-19，该权限面向系统应用开放；从API 20开始，面向普通应用开放。
  readWholeCalendar(
    'ohos.permission.READ_WHOLE_CALENDAR',
    '允许应用读取所有的日历信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
    changeNote: '在API 9-19，该权限面向系统应用开放；从API 20开始，面向普通应用开放。',
  ),
  /// ohos.permission.READ_WRITE_DESKTOP_DIRECTORY · system_basic · user_grant · since 11
  ///
  /// 允许应用访问公共目录下Desktop目录及子目录。
  readWriteDesktopDirectory(
    'ohos.permission.READ_WRITE_DESKTOP_DIRECTORY',
    '允许应用访问公共目录下Desktop目录及子目录。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 11,
  ),
  /// ohos.permission.READ_WRITE_DOCUMENTS_DIRECTORY · normal · user_grant · since 11
  ///
  /// 允许应用访问公共目录下的Documents目录及子目录。
  ///
  /// 变更信息：API 11，权限级别为system_basic；从API 12开始，变更为normal。
  readWriteDocumentsDirectory(
    'ohos.permission.READ_WRITE_DOCUMENTS_DIRECTORY',
    '允许应用访问公共目录下的Documents目录及子目录。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 11,
    changeNote: 'API 11，权限级别为system_basic；从API 12开始，变更为normal。',
  ),
  /// ohos.permission.READ_WRITE_DOWNLOAD_DIRECTORY · normal · user_grant · since 11
  ///
  /// 允许应用访问公共目录下Download目录及子目录。
  ///
  /// 变更信息：API 11，权限级别为system_basic；从API 12开始，变更为normal。
  readWriteDownloadDirectory(
    'ohos.permission.READ_WRITE_DOWNLOAD_DIRECTORY',
    '允许应用访问公共目录下Download目录及子目录。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 11,
    changeNote: 'API 11，权限级别为system_basic；从API 12开始，变更为normal。',
  ),
  /// ohos.permission.READ_WRITE_USB_DEV · system_basic · system_grant · since 13
  ///
  /// 允许应用连接设备，并通过USB调试读写该设备。
  readWriteUsbDev(
    'ohos.permission.READ_WRITE_USB_DEV',
    '允许应用连接设备，并通过USB调试读写该设备。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 13,
  ),
  /// ohos.permission.READ_WRITE_USER_FILE · system_basic · system_grant · since 13
  ///
  /// 允许应用访问并修改用户目录下的文件。
  readWriteUserFile(
    'ohos.permission.READ_WRITE_USER_FILE',
    '允许应用访问并修改用户目录下的文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 13,
  ),
  /// ohos.permission.REGISTER_ANTIVIRUS · system_basic · system_grant · since 20
  ///
  /// 允许企业防病毒软件向系统注册、更新基本信息。
  registerAntivirus(
    'ohos.permission.REGISTER_ANTIVIRUS',
    '允许企业防病毒软件向系统注册、更新基本信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.REGISTER_OBJECTEDITOR_EXTENSION · system_basic · system_grant · since 24
  ///
  /// 允许应用注册ObjectEditorExtensionAbility组件。
  registerObjecteditorExtension(
    'ohos.permission.REGISTER_OBJECTEDITOR_EXTENSION',
    '允许应用注册ObjectEditorExtensionAbility组件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 24,
  ),
  /// ohos.permission.REQUEST_LOCAL_ACCOUNT_AUTHORIZATION · normal · system_grant · since 26
  ///
  /// 允许应用获取本地账号授权。
  requestLocalAccountAuthorization(
    'ohos.permission.REQUEST_LOCAL_ACCOUNT_AUTHORIZATION',
    '允许应用获取本地账号授权。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.RUNNING_LOCK · normal · system_grant · since 7
  ///
  /// 允许应用获取运行锁，保证应用在后台的持续运行。
  runningLock(
    'ohos.permission.RUNNING_LOCK',
    '允许应用获取运行锁，保证应用在后台的持续运行。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.RUNNING_STATE_OBSERVER · system_basic · system_grant · since 7
  ///
  /// 允许应用监听应用状态。
  ///
  /// 变更信息：API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。
  runningStateObserver(
    'ohos.permission.RUNNING_STATE_OBSERVER',
    '允许应用监听应用状态。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 7,
    changeNote: 'API 7-13该权限仅向系统应用开放；从API 14开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.RUN_DYN_CODE · normal · system_grant · since 11
  ///
  /// 允许系统方舟运行时引擎在受限模式下执行动态下发的方舟字节码。
  runDynCode(
    'ohos.permission.RUN_DYN_CODE',
    '允许系统方舟运行时引擎在受限模式下执行动态下发的方舟字节码。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 11,
  ),
  /// ohos.permission.SCAN_REMEDIATE_VIRUS · system_basic · system_grant · since 24
  ///
  /// 允许应用执行病毒扫描和处置操作。
  scanRemediateVirus(
    'ohos.permission.SCAN_REMEDIATE_VIRUS',
    '允许应用执行病毒扫描和处置操作。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 24,
  ),
  /// ohos.permission.SET_ABILITY_INSTANCE_INFO · normal · system_grant · since 15
  ///
  /// 允许应用单独配置每个Ability的图标和标签信息。
  setAbilityInstanceInfo(
    'ohos.permission.SET_ABILITY_INSTANCE_INFO',
    '允许应用单独配置每个Ability的图标和标签信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 15,
  ),
  /// ohos.permission.SET_ENTERPRISE_INFO · system_basic · system_grant · since 9
  ///
  /// 允许设备管理应用设置企业信息。
  setEnterpriseInfo(
    'ohos.permission.SET_ENTERPRISE_INFO',
    '允许设备管理应用设置企业信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.mdm,
    since: 9,
  ),
  /// ohos.permission.SET_FILE_GUARD_POLICY · system_basic · system_grant · since 10
  ///
  /// 允许应用下发文件管控策略。
  ///
  /// 变更信息：API 10-14时，其权限级别为system_core，仅面向MDM应用开放；从API 14开始，权限级别变更为system_basic，开放范围变更为企业普通应用。
  setFileGuardPolicy(
    'ohos.permission.SET_FILE_GUARD_POLICY',
    '允许应用下发文件管控策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 10,
    changeNote: 'API 10-14时，其权限级别为system_core，仅面向MDM应用开放；从API 14开始，权限级别变更为system_basic，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.SET_NETWORK_INFO · normal · system_grant · since 8
  ///
  /// 允许应用配置数据网络。
  setNetworkInfo(
    'ohos.permission.SET_NETWORK_INFO',
    '允许应用配置数据网络。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.SET_NET_EXT_ATTRIBUTE · system_basic · system_grant · since 20
  ///
  /// 允许应用设置网络扩展属性。
  setNetExtAttribute(
    'ohos.permission.SET_NET_EXT_ATTRIBUTE',
    '允许应用设置网络扩展属性。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.SET_PAC_URL · system_basic · system_grant · since 15
  ///
  /// 允许应用设置代理自动配置脚本地址。
  setPacUrl(
    'ohos.permission.SET_PAC_URL',
    '允许应用设置代理自动配置脚本地址。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.SET_SYSTEMSHARE_APPLAUNCHTRUSTLIST · system_basic · system_grant · since 21
  ///
  /// 允许应用配置系统分享的目标应用名单。
  setSystemshareApplaunchtrustlist(
    'ohos.permission.SET_SYSTEMSHARE_APPLAUNCHTRUSTLIST',
    '允许应用配置系统分享的目标应用名单。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 21,
  ),
  /// ohos.permission.SET_TELEPHONY_ESIM_STATE_OPEN · system_basic · system_grant · since 13
  ///
  /// 允许运营商应用添加eSIM配置文件。
  ///
  /// 变更信息：在API 13，权限等级为normal；从API 14开始，权限等级变更为system_basic。
  setTelephonyEsimStateOpen(
    'ohos.permission.SET_TELEPHONY_ESIM_STATE_OPEN',
    '允许运营商应用添加eSIM配置文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 13,
    changeNote: '在API 13，权限等级为normal；从API 14开始，权限等级变更为system_basic。',
  ),
  /// ohos.permission.SET_WIFI_CONFIG · system_basic · system_grant · since 8
  ///
  /// 允许应用配置Wi-Fi信息。
  ///
  /// 变更信息：API 8-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。
  setWifiConfig(
    'ohos.permission.SET_WIFI_CONFIG',
    '允许应用配置Wi-Fi信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 8,
    changeNote: 'API 8-14该权限仅向系统应用开放；从API 15开始，开放范围变更为企业普通应用。',
  ),
  /// ohos.permission.SET_WIFI_INFO · normal · system_grant · since 8
  ///
  /// 允许应用配置Wi-Fi设备。
  setWifiInfo(
    'ohos.permission.SET_WIFI_INFO',
    '允许应用配置Wi-Fi设备。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.SET_WINDOW_ALPHA · system_basic · system_grant · since 26
  ///
  /// 允许应用设置主窗口容器透明。
  setWindowAlpha(
    'ohos.permission.SET_WINDOW_ALPHA',
    '允许应用设置主窗口容器透明。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.SET_WINDOW_TOUCH_AREAS · system_basic · system_grant · since 26
  ///
  /// 允许应用设置窗口事件热区，非热区事件将被透传。
  setWindowTouchAreas(
    'ohos.permission.SET_WINDOW_TOUCH_AREAS',
    '允许应用设置窗口事件热区，非热区事件将被透传。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.SET_WINDOW_TRANSPARENT · normal · system_grant · since 20
  ///
  /// 允许应用设置主窗容器透明和去除主窗外边框阴影。
  ///
  /// 变更信息：API 20-22，该权限仅支持在PC/2in1设备上申请；从API 23 开始，增加支持在平板上申请。
  setWindowTransparent(
    'ohos.permission.SET_WINDOW_TRANSPARENT',
    '允许应用设置主窗容器透明和去除主窗外边框阴影。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
    changeNote: 'API 20-22，该权限仅支持在PC/2in1设备上申请；从API 23 开始，增加支持在平板上申请。',
  ),
  /// ohos.permission.SHORT_TERM_WRITE_IMAGEVIDEO · system_basic · system_grant · since 12
  ///
  /// 允许应用保存图片、视频到用户公共目录。
  shortTermWriteImagevideo(
    'ohos.permission.SHORT_TERM_WRITE_IMAGEVIDEO',
    '允许应用保存图片、视频到用户公共目录。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 12,
  ),
  /// ohos.permission.START_PROVISIONING_MESSAGE · system_basic · system_grant · since 15
  ///
  /// 允许应用启动设备管理业务部署流程，将该应用激活为个人设备管理应用。
  startProvisioningMessage(
    'ohos.permission.START_PROVISIONING_MESSAGE',
    '允许应用启动设备管理业务部署流程，将该应用激活为个人设备管理应用。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.START_WINDOW_BELOW_LOCK_SCREEN · normal · system_grant · since 21
  ///
  /// 允许应用在锁屏状态下被启动。
  startWindowBelowLockScreen(
    'ohos.permission.START_WINDOW_BELOW_LOCK_SCREEN',
    '允许应用在锁屏状态下被启动。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 21,
  ),
  /// ohos.permission.STORE_PERSISTENT_DATA · normal · system_grant · since 11
  ///
  /// 允许应用存储持久化的数据，该数据直到设备恢复出厂设置或重装系统才会被清除。
  storePersistentData(
    'ohos.permission.STORE_PERSISTENT_DATA',
    '允许应用存储持久化的数据，该数据直到设备恢复出厂设置或重装系统才会被清除。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 11,
  ),
  /// ohos.permission.STYLUS_FRAME_BOOST · normal · system_grant · since 26
  ///
  /// 允许应用使用手写笔跟手性的增强接口。
  stylusFrameBoost(
    'ohos.permission.STYLUS_FRAME_BOOST',
    '允许应用使用手写笔跟手性的增强接口。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.SUBSCRIBE_NOTIFICATION · system_basic · system_grant · since 22
  ///
  /// 允许应用读取系统或者已安装应用发布的通知。
  subscribeNotification(
    'ohos.permission.SUBSCRIBE_NOTIFICATION',
    '允许应用读取系统或者已安装应用发布的通知。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 22,
  ),
  /// ohos.permission.SUPPORT_APP_SERVICE_EXTENSION · system_basic · system_grant · since 20
  ///
  /// 允许应用作为AppServiceExtension被拉起。
  supportAppServiceExtension(
    'ohos.permission.SUPPORT_APP_SERVICE_EXTENSION',
    '允许应用作为AppServiceExtension被拉起。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.SUPPORT_CROSS_APP_EMBED_FOR_OA · system_basic · system_grant · since 26
  ///
  /// 允许应用跨应用拉起EmbeddedUIExtension。
  supportCrossAppEmbedForOa(
    'ohos.permission.SUPPORT_CROSS_APP_EMBED_FOR_OA',
    '允许应用跨应用拉起EmbeddedUIExtension。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.SUPPORT_INSTALL_ON_U1 · system_basic · system_grant · since 20
  ///
  /// 允许企业普通应用安装在特定用户下。
  supportInstallOnU1(
    'ohos.permission.SUPPORT_INSTALL_ON_U1',
    '允许企业普通应用安装在特定用户下。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.SUPPORT_NP_PLUGIN_FOR_WEB · system_basic · system_grant · since 26
  ///
  /// 允许应用释放插件库。
  supportNpPluginForWeb(
    'ohos.permission.SUPPORT_NP_PLUGIN_FOR_WEB',
    '允许应用释放插件库。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.SYNC_ROOT_MANAGER · system_basic · system_grant · since 26
  ///
  /// 允许应用管理云盘同步文件夹。
  syncRootManager(
    'ohos.permission.SYNC_ROOT_MANAGER',
    '允许应用管理云盘同步文件夹。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.SYSTEM_FLOAT_WINDOW · system_basic · system_grant · since 7
  ///
  /// 允许应用使用悬浮窗的能力。
  systemFloatWindow(
    'ohos.permission.SYSTEM_FLOAT_WINDOW',
    '允许应用使用悬浮窗的能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 7,
  ),
  /// ohos.permission.TIMEOUT_SCREENOFF_DISABLE_LOCK · normal · system_grant · since 22
  ///
  /// 允许应用使能超时息屏不锁屏功能。
  timeoutScreenoffDisableLock(
    'ohos.permission.TIMEOUT_SCREENOFF_DISABLE_LOCK',
    '允许应用使能超时息屏不锁屏功能。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 22,
  ),
  /// ohos.permission.UPDATE_SCOPE_FONT · normal · system_grant · since 26
  ///
  /// 允许应用管理应用级和会话级字体。
  updateScopeFont(
    'ohos.permission.UPDATE_SCOPE_FONT',
    '允许应用管理应用级和会话级字体。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.USE_BLUETOOTH · normal · system_grant · since 8
  ///
  /// 允许应用查看蓝牙的配置。
  useBluetooth(
    'ohos.permission.USE_BLUETOOTH',
    '允许应用查看蓝牙的配置。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 8,
  ),
  /// ohos.permission.USE_FLOAT_BALL · system_basic · system_grant · since 20
  ///
  /// 允许应用使用闪控球的能力。
  ///
  /// 变更信息：从API版本26.0.0开始，增加支持在PC/2in1上申请。
  useFloatBall(
    'ohos.permission.USE_FLOAT_BALL',
    '允许应用使用闪控球的能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
    changeNote: '从API版本26.0.0开始，增加支持在PC/2in1上申请。',
  ),
  /// ohos.permission.USE_FRAUD_APP_PICKER · system_basic · system_grant · since 18
  ///
  /// 允许应用使用诈骗应用选择器，获取应用信息。
  useFraudAppPicker(
    'ohos.permission.USE_FRAUD_APP_PICKER',
    '允许应用使用诈骗应用选择器，获取应用信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 18,
  ),
  /// ohos.permission.USE_FRAUD_CALL_LOG_PICKER · system_basic · system_grant · since 15
  ///
  /// 允许应用使用诈骗通话记录选择器，获取通话记录内容。
  useFraudCallLogPicker(
    'ohos.permission.USE_FRAUD_CALL_LOG_PICKER',
    '允许应用使用诈骗通话记录选择器，获取通话记录内容。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.USE_FRAUD_MESSAGES_PICKER · system_basic · system_grant · since 15
  ///
  /// 允许应用使用诈骗短信选择器，获取短信内容。
  useFraudMessagesPicker(
    'ohos.permission.USE_FRAUD_MESSAGES_PICKER',
    '允许应用使用诈骗短信选择器，获取短信内容。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 15,
  ),
  /// ohos.permission.VIBRATE · normal · system_grant · since 7
  ///
  /// 允许应用控制马达振动。
  vibrate(
    'ohos.permission.VIBRATE',
    '允许应用控制马达振动。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 7,
  ),
  /// ohos.permission.VISIBLE_WINDOW_INFO · system_basic · system_grant · since 18
  ///
  /// 允许应用获取当前屏幕的可见窗口信息。
  visibleWindowInfo(
    'ohos.permission.VISIBLE_WINDOW_INFO',
    '允许应用获取当前屏幕的可见窗口信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 18,
  ),
  /// ohos.permission.WEB_NATIVE_MESSAGING · system_basic · system_grant · since 21
  ///
  /// 允许应用使用Web本地通信能力。
  ///
  /// 变更信息：从API版本24开始，增加支持在手机和平板上申请。
  webNativeMessaging(
    'ohos.permission.WEB_NATIVE_MESSAGING',
    '允许应用使用Web本地通信能力。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 21,
    changeNote: '从API版本24开始，增加支持在手机和平板上申请。',
  ),
  /// ohos.permission.WINDOW_TOPMOST · normal · system_grant · since 13
  ///
  /// 允许应用将窗口设置为应用置顶窗口。
  windowTopmost(
    'ohos.permission.WINDOW_TOPMOST',
    '允许应用将窗口设置为应用置顶窗口。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 13,
  ),
  /// ohos.permission.WRITE_AUDIO · system_basic · user_grant · since 9
  ///
  /// 允许修改用户公共目录的音频文件。
  writeAudio(
    'ohos.permission.WRITE_AUDIO',
    '允许修改用户公共目录的音频文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
  ),
  /// ohos.permission.WRITE_CALENDAR · normal · user_grant · since 8
  ///
  /// 允许应用添加、移除或更改日历活动。
  writeCalendar(
    'ohos.permission.WRITE_CALENDAR',
    '允许应用添加、移除或更改日历活动。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 8,
  ),
  /// ohos.permission.WRITE_CONTACTS · system_basic · user_grant · since 8
  ///
  /// 允许应用添加、移除或更改联系人数据。
  writeContacts(
    'ohos.permission.WRITE_CONTACTS',
    '允许应用添加、移除或更改联系人数据。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 8,
  ),
  /// ohos.permission.WRITE_IMAGEVIDEO · system_basic · user_grant · since 9
  ///
  /// 允许修改用户公共目录的图片或视频文件。
  writeImagevideo(
    'ohos.permission.WRITE_IMAGEVIDEO',
    '允许修改用户公共目录的图片或视频文件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
  ),
  /// ohos.permission.WRITE_MEDIA · normal · user_grant · since 7
  ///
  /// 允许应用读写用户外部存储中的媒体文件信息。
  writeMedia(
    'ohos.permission.WRITE_MEDIA',
    '允许应用读写用户外部存储中的媒体文件信息。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.openUserGrant,
    since: 7,
  ),
  /// ohos.permission.WRITE_WHOLE_CALENDAR · system_basic · user_grant · since 9
  ///
  /// 允许应用添加、移除或更改所有的日历活动。
  ///
  /// 变更信息：在API 9-19，该权限面向系统应用开放；从API 20开始，面向普通应用开放。
  writeWholeCalendar(
    'ohos.permission.WRITE_WHOLE_CALENDAR',
    '允许应用添加、移除或更改所有的日历活动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.userGrant,
    category: PermissionCategory.restricted,
    since: 9,
    changeNote: '在API 9-19，该权限面向系统应用开放；从API 20开始，面向普通应用开放。',
  ),
  /// ohos.permission.atomicService.MANAGE_AGING · system_basic · system_grant · since 23
  ///
  /// 允许元服务申请差异化的老化策略。
  atomicserviceManageAging(
    'ohos.permission.atomicService.MANAGE_AGING',
    '允许元服务申请差异化的老化策略。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 23,
  ),
  /// ohos.permission.atomicService.MANAGE_STORAGE · system_basic · system_grant · since 20
  ///
  /// 允许元服务小游戏进行存储空间大小的管理。
  atomicserviceManageStorage(
    'ohos.permission.atomicService.MANAGE_STORAGE',
    '允许元服务小游戏进行存储空间大小的管理。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
  ),
  /// ohos.permission.kernel.ALLOW_DEBUG · normal · system_grant · since 20
  ///
  /// 允许C/C++程序被调试。
  kernelAllowDebug(
    'ohos.permission.kernel.ALLOW_DEBUG',
    '允许C/C++程序被调试。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.kernel.ALLOW_EXECUTABLE_FORT_MEMORY · system_basic · system_grant · since 14
  ///
  /// 允许系统JS引擎申请带MAP_FORT标识的匿名可执行内存。
  kernelAllowExecutableFortMemory(
    'ohos.permission.kernel.ALLOW_EXECUTABLE_FORT_MEMORY',
    '允许系统JS引擎申请带MAP_FORT标识的匿名可执行内存。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 14,
  ),
  /// ohos.permission.kernel.ALLOW_PTRACE_READ · system_basic · system_grant · since 26
  ///
  /// 允许应用通过PTRACE读能力获取应用内进程的寄存器及内存信息。
  kernelAllowPtraceRead(
    'ohos.permission.kernel.ALLOW_PTRACE_READ',
    '允许应用通过PTRACE读能力获取应用内进程的寄存器及内存信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.kernel.ALLOW_WRITABLE_CODE_MEMORY · system_basic · system_grant · since 14
  ///
  /// 允许应用申请可写可执行匿名内存，该能力主要用于为应用自带引擎（如 JS 引擎、游戏脚本引擎等）提供即时编译（JIT）能力，提升代码执行效率。
  kernelAllowWritableCodeMemory(
    'ohos.permission.kernel.ALLOW_WRITABLE_CODE_MEMORY',
    '允许应用申请可写可执行匿名内存，该能力主要用于为应用自带引擎（如 JS 引擎、游戏脚本引擎等）提供即时编译（JIT）能力，提升代码执行效率。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 14,
  ),
  /// ohos.permission.kernel.AS_LDK_DRIVER · system_basic · system_grant · since 26
  ///
  /// 允许应用安装PCIe驱动。
  kernelAsLdkDriver(
    'ohos.permission.kernel.AS_LDK_DRIVER',
    '允许应用安装PCIe驱动。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.kernel.AUTH_AUDIT_EVENT · system_basic · system_grant · since 20
  ///
  /// 允许企业安全应用阻断安全审计事件。
  kernelAuthAuditEvent(
    'ohos.permission.kernel.AUTH_AUDIT_EVENT',
    '允许企业安全应用阻断安全审计事件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 20,
  ),
  /// ohos.permission.kernel.DEBUGGER · normal · system_grant · since 20
  ///
  /// 允许应用获取调试能力。
  kernelDebugger(
    'ohos.permission.kernel.DEBUGGER',
    '允许应用获取调试能力。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.kernel.DISABLE_CODE_MEMORY_PROTECTION · system_basic · system_grant · since 14
  ///
  /// 允许应用禁用本应用的代码运行时完整性保护。
  kernelDisableCodeMemoryProtection(
    'ohos.permission.kernel.DISABLE_CODE_MEMORY_PROTECTION',
    '允许应用禁用本应用的代码运行时完整性保护。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 14,
  ),
  /// ohos.permission.kernel.DISABLE_GOTPLT_RO_PROTECTION · system_basic · system_grant · since 17
  ///
  /// 允许应用关闭进程内.got.plt段的只读保护。
  kernelDisableGotpltRoProtection(
    'ohos.permission.kernel.DISABLE_GOTPLT_RO_PROTECTION',
    '允许应用关闭进程内.got.plt段的只读保护。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 17,
  ),
  /// ohos.permission.kernel.EXEMPT_ANONYMOUS_EXECUTABLE_MEMORY · normal · system_grant · since 23
  ///
  /// 允许声明匿名可执行内存。
  kernelExemptAnonymousExecutableMemory(
    'ohos.permission.kernel.EXEMPT_ANONYMOUS_EXECUTABLE_MEMORY',
    '允许声明匿名可执行内存。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 23,
  ),
  /// ohos.permission.kernel.IGNORE_LIBRARY_VALIDATION · normal · system_grant · since 20
  ///
  /// 允许独立二进制程序加载具有不同ownerid的独立二进制SO。
  kernelIgnoreLibraryValidation(
    'ohos.permission.kernel.IGNORE_LIBRARY_VALIDATION',
    '允许独立二进制程序加载具有不同ownerid的独立二进制SO。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.kernel.LOAD_CERTSIGN_LIBRARY · system_basic · system_grant · since 26
  ///
  /// 允许应用加载二进制证书签名与调试证书签名的共享库。
  kernelLoadCertsignLibrary(
    'ohos.permission.kernel.LOAD_CERTSIGN_LIBRARY',
    '允许应用加载二进制证书签名与调试证书签名的共享库。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.kernel.LOAD_CERTSIGN_LIBRARY_FOR_WEB · system_basic · system_grant · since 26
  ///
  /// 允许应用加载二进制证书签名的插件库。
  kernelLoadCertsignLibraryForWeb(
    'ohos.permission.kernel.LOAD_CERTSIGN_LIBRARY_FOR_WEB',
    '允许应用加载二进制证书签名的插件库。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.kernel.LOAD_INDEPENDENT_LIBRARY · system_basic · system_grant · since 20
  ///
  /// 允许应用加载二进制证书签名、调试证书签名、自签名的共享库。
  ///
  /// 变更信息：在API 20-21，该权限面向系统应用开放；从API 22开始，面向普通应用开放。
  kernelLoadIndependentLibrary(
    'ohos.permission.kernel.LOAD_INDEPENDENT_LIBRARY',
    '允许应用加载二进制证书签名、调试证书签名、自签名的共享库。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 20,
    changeNote: '在API 20-21，该权限面向系统应用开放；从API 22开始，面向普通应用开放。',
  ),
  /// ohos.permission.kernel.NET_RAW · normal · system_grant · since 20
  ///
  /// 允许应用抓取网络数据包。
  kernelNetRaw(
    'ohos.permission.kernel.NET_RAW',
    '允许应用抓取网络数据包。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 20,
  ),
  /// ohos.permission.kernel.SUPPORT_LOCAL_PLUGIN · system_basic · system_grant · since 26
  ///
  /// 允许应用安装与加载自分发插件。
  kernelSupportLocalPlugin(
    'ohos.permission.kernel.SUPPORT_LOCAL_PLUGIN',
    '允许应用安装与加载自分发插件。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.kernel.TRAFFIC_FILTER · system_basic · system_grant · since 26
  ///
  /// 允许应用在网络流量路径内检查数据包并决定是否放行，以及将网络流量重定向到本地端口。
  kernelTrafficFilter(
    'ohos.permission.kernel.TRAFFIC_FILTER',
    '允许应用在网络流量路径内检查数据包并决定是否放行，以及将网络流量重定向到本地端口。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 26,
  ),
  /// ohos.permission.kernel.USB_CAPTURE · normal · system_grant · since 26
  ///
  /// 允许应用抓取USB数据包。
  kernelUsbCapture(
    'ohos.permission.kernel.USB_CAPTURE',
    '允许应用抓取USB数据包。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.sec.ACCESS_UDID · system_basic · system_grant · since 7
  ///
  /// 允许应用获取UDID。
  ///
  /// 变更信息：API 7-19该权限仅向系统应用开放；从API 20开始，开放范围从系统应用变更为企业普通应用。
  secAccessUdid(
    'ohos.permission.sec.ACCESS_UDID',
    '允许应用获取UDID。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.enterprise,
    since: 7,
    changeNote: 'API 7-19该权限仅向系统应用开放；从API 20开始，开放范围从系统应用变更为企业普通应用。',
  ),
  /// ohos.permission.vehicle.ACCELERATOR_PEDAL_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用订阅、获取加速踏板对手件状态信息。
  vehicleAcceleratorPedalInfo(
    'ohos.permission.vehicle.ACCELERATOR_PEDAL_INFO',
    '允许应用订阅、获取加速踏板对手件状态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.ACCESS_CAR_SECURITY_PRIVACY · normal · system_grant · since 26
  ///
  /// 允许应用访问车载安全隐私服务的接口。
  vehicleAccessCarSecurityPrivacy(
    'ohos.permission.vehicle.ACCESS_CAR_SECURITY_PRIVACY',
    '允许应用访问车载安全隐私服务的接口。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.vehicle.BRAKE_PEDAL_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用订阅、获取制动踏板对手件状态信息。
  vehicleBrakePedalInfo(
    'ohos.permission.vehicle.BRAKE_PEDAL_INFO',
    '允许应用订阅、获取制动踏板对手件状态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.CONTROL_INTERIOR_LIGHT · system_basic · system_grant · since 26
  ///
  /// 允许应用设置车内灯光对手件状态。
  vehicleControlInteriorLight(
    'ohos.permission.vehicle.CONTROL_INTERIOR_LIGHT',
    '允许应用设置车内灯光对手件状态。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.DRIVE_INFORMATION_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用订阅、获取行车信息模块对手件状态信息。
  vehicleDriveInformationInfo(
    'ohos.permission.vehicle.DRIVE_INFORMATION_INFO',
    '允许应用订阅、获取行车信息模块对手件状态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.HIMA_DATA_READ · normal · system_grant · since 26
  ///
  /// 允许应用读取HIMA云数据。
  vehicleHimaDataRead(
    'ohos.permission.vehicle.HIMA_DATA_READ',
    '允许应用读取HIMA云数据。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.vehicle.HIMA_DATA_WRITE · normal · system_grant · since 26
  ///
  /// 允许应用将数据写入HIMA云。
  vehicleHimaDataWrite(
    'ohos.permission.vehicle.HIMA_DATA_WRITE',
    '允许应用将数据写入HIMA云。',
    level: PermissionLevel.normal,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.openSystemGrant,
    since: 26,
  ),
  /// ohos.permission.vehicle.INTERIOR_LIGHT_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用订阅、获取车内灯光对手件状态信息。
  vehicleInteriorLightInfo(
    'ohos.permission.vehicle.INTERIOR_LIGHT_INFO',
    '允许应用订阅、获取车内灯光对手件状态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.MMA_ENERGYREFILL · system_basic · system_grant · since 26
  ///
  /// 允许车上应用获取当前车辆的补能状态。
  vehicleMmaEnergyrefill(
    'ohos.permission.vehicle.MMA_ENERGYREFILL',
    '允许车上应用获取当前车辆的补能状态。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.MMA_SPATIALACTION · system_basic · system_grant · since 26
  ///
  /// 允许车载应用调用空间手势接口，完成乘客与屏幕隔空交互。
  vehicleMmaSpatialaction(
    'ohos.permission.vehicle.MMA_SPATIALACTION',
    '允许车载应用调用空间手势接口，完成乘客与屏幕隔空交互。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.MMA_WEATHER · system_basic · system_grant · since 26
  ///
  /// 允许车上应用获取车辆所处环境的实时天气。
  vehicleMmaWeather(
    'ohos.permission.vehicle.MMA_WEATHER',
    '允许车上应用获取车辆所处环境的实时天气。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  /// ohos.permission.vehicle.STEERINGWHEEL_INFO · system_basic · system_grant · since 26
  ///
  /// 允许应用订阅、获取方向盘对手件状态信息。
  vehicleSteeringwheelInfo(
    'ohos.permission.vehicle.STEERINGWHEEL_INFO',
    '允许应用订阅、获取方向盘对手件状态信息。',
    level: PermissionLevel.systemBasic,
    grantMode: PermissionGrantMode.systemGrant,
    category: PermissionCategory.restricted,
    since: 26,
  ),
  ;

  const OhosPermission(
    this.value,
    this.description, {
    required this.level,
    required this.grantMode,
    required this.category,
    this.since,
    this.changeNote,
  });

  /// 鸿蒙权限名字符串，如 `ohos.permission.READ_PASTEBOARD`。
  final String value;

  /// 官方文档里的一句话说明（抓不到时为空串）。
  final String description;

  /// 权限级别。
  final PermissionLevel level;

  /// 授权方式：安装即授予 / 运行时弹窗 / 用户去设置页手动开启。
  final PermissionGrantMode grantMode;

  /// 权限所在的官方分类页。
  final PermissionCategory category;

  /// 起始版本（API level），抓不到时为 null。
  final int? since;

  /// 官方文档「变更信息」原文（没有变更记录时为 null）。
  final String? changeNote;

  /// 是否需要运行时向用户申请（`user_grant`）。
  bool get needsUserGrant => grantMode == PermissionGrantMode.userGrant;

  /// 是否属于「受限开放权限」：签名 Profile 里必须声明 ACL。
  bool get restricted => category == PermissionCategory.restricted;

  /// [restricted] 的同义读法，供「要不要配 ACL」的判断直接使用。
  bool get needsAcl => restricted;

  static final Map<String, OhosPermission> _byValue =
      <String, OhosPermission>{for (final OhosPermission p in values) p.value: p};

  /// 从字符串反查（枚举里没有该权限时返回 null）。
  static OhosPermission? fromValue(String value) => _byValue[value];
}
