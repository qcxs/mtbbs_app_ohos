/// gal 的鸿蒙实现是纯原生插件，Dart 侧无需任何代码。
///
/// `gal` 包本身用 `MethodChannel('gal')` 与原生通信，导入本包并把
/// `gal_ohos` 作为依赖即可（`ohos/` 里的 ArkTS 插件负责应答）。
library;
