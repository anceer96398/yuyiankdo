# NOTICE · 第三方组件与素材归属

本文件列明本仓库引用的第三方开发库与语音包素材的归属信息。本项目源码的许可见 LICENSE；
第三方组件与素材不受本项目许可覆盖，仍遵循其各自原有协议与版权声明。

## 一、第三方开发依赖（deps/）

| 组件 | 版本 | 坐标 | 归属 |
|---|---|---|---|
| Shizuku API | 13.1.5 | `dev.rikka.shizuku:api:13.1.5` | Rikka / Shizuku 开源项目 |
| Shizuku Provider | 13.1.5 | `dev.rikka.shizuku:provider:13.1.5` | Rikka / Shizuku 开源项目 |
| Shizuku AIDL | 13.1.5 | `dev.rikka.shizuku:aidl:13.1.5` | Rikka / Shizuku 开源项目 |
| Shizuku Shared | 13.1.5 | `dev.rikka.shizuku:shared:13.1.5` | Rikka / Shizuku 开源项目 |

- 上述 aar 仅作为编译期依赖打入工程，其版权与许可以上游 Shizuku 项目仓库声明为准。
- 真实包名：封装类 `rikka.shizuku.Shizuku`、远程进程 `rikka.shizuku.ShizukuRemoteProcess`、
  Binder 容器 `moe.shizuku.api.BinderContainer`、Provider `rikka.shizuku.ShizukuProvider`。

## 二、语音包素材归属（packs/）

仓库内语音包 `.bank` / `.mp3` 素材来源于网络，版权归原作者所有，本项目仅作搬运与格式整理，
不主张素材权利。

| 清单名称 | 素材原作者 | 搬运 |
|---|---|---|
| WTM_砂狼白子中系语音包 | KoseiKiki | Ance |
| WTM_优香中系语音包 | KoseiKiki | Ance |
| WTM_凯伊日系语音包 | drggggS | Ance |

- 使用、再分发素材前，请自行确认授权合规；如原作者要求移除，将按要求处理。

## 三、开发平台

- 本工程基于结绳（Tiecode）可视化安卓开发环境编写，`.t` 窗口源码与结绳平台相关，
  结绳 IDE 及其基础类库的权利归结绳官方所有。

## 四、其他

- 项目默认适配《战争雷霆》手游 `com.gaijingames.wtm`；游戏名称与相关权益归游戏发行方所有，
  本仓库与游戏官方无隶属或授权关系。
