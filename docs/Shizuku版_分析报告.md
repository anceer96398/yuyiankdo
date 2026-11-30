# 语音包替换器 3.5 · Shizuku 版 静态分析报告

> 分析对象：`语音包替换器_3.5_Shizuku版.apk`（743614 字节，3 个 dex，416 个类）
> 对照基线：`voicepack_3.5.apk`（原版普通 File API 版，607975 字节，2 个 dex，286 个类）
> 方式：androguard 静态解包 + Manifest/字节码/字符串交叉引用；未在真机运行。

## 1. 结论速览

- 这是在原版 3.5 基础上，为绕过 **Android 11+ 分区存储**（普通 App 写不进别人的 `Android/data/<包名>`）做的 **Shizuku(shell uid) 中转版**。
- 思路两段式：
  1. App 自己只把 `.bank` 写进**自身私有目录暂存区 stage**（普通 File API 就能写成功）；
  2. 再由 **Shizuku 授予的 shell 权限**拉起一个常驻 watcher 后台脚本，把 stage 里的 `.bank` 搬进游戏 `Android/data/.../files/sound`。
- 绑定与搬运**全部内嵌在 APK 里**：启动时自动发 Shizuku 绑定广播，授权回调后由 App 代码经 `IShizukuService` binder 直接 `exec` 启动 watcher。**不依赖外部 `.sh` 脚本，也不需要手动进 rish/MT 敲命令**（这一点和随附「收件人必读.txt」的描述有出入，见第 6 节）。
- 同包名、与原版**同一套调试签名**（证书 SHA256 指纹一致），并非说明里写的“新证书”。

## 2. 包信息（实测 Manifest）

| 项 | 值 |
|---|---|
| 包名 | `anceer.yuyinbaotihuanqi.v35`（与原版相同） |
| versionName / versionCode | `3.5` / `1` |
| minSdk / targetSdk | `6` / `10`（旧存储模型，`requestLegacyExternalStorage=true`） |
| compileSdk | 35 |
| debuggable | `true`（调试包，正式分发应关闭） |
| usesCleartextTraffic | `true`（允许明文 http） |
| Application | `…v35.TiecodeDebugApplication`（结绳调试应用类） |
| 主 Activity | `…v35.rn_1`（LAUNCHER, exported） |
| 其他 Activity | `rn_138`（设置）、`rn_182`、`rn_267`（关于/在线） |
| Service / Receiver | Manifest 未注册自有 service、receiver |
| Provider | `androidx.startup.InitializationProvider`，authorities `…v35.shizuku`，exported，挂 `INTERACT_ACROSS_USERS_FULL` 权限声明 |

### 权限声明

- `android.permission.READ_EXTERNAL_STORAGE`
- `android.permission.WRITE_EXTERNAL_STORAGE`
- `android.permission.MANAGE_EXTERNAL_STORAGE`
- `android.permission.INTERNET`
- `moe.shizuku.manager.permission.API_V23`（Shizuku API v23）

> `INTERACT_ACROSS_USERS_FULL` 是系统级签名/特权权限，普通三方 App 申请不到，这里只是 provider 上的声明属性，运行时并不持有。

### 签名对比

| APK | 证书 SHA256 指纹 |
|---|---|
| 原版 voicepack_3.5.apk | `A4:0D:A8:0A:59:D1:70:CA:A9:50:CF:15:C1:8C:45:4D:47:A3:9B:26:98:9D:8B:64:0E:CD:74:5B:A7:1B:F5:DC` |
| Shizuku 版 | `A4:0D:A8:0A:59:D1:70:CA:A9:50:CF:15:C1:8C:45:4D:47:A3:9B:26:98:9D:8B:64:0E:CD:74:5B:A7:1B:F5:DC` |

指纹完全相同 → 同一结绳默认调试密钥对。同包名 + 同签名，理论上可直接覆盖安装；说明里“新证书、必须先卸载”不成立（先卸载清旧数据仍是稳妥做法）。

## 3. 工作原理与调用链

### 3.1 启动阶段（`TiecodeDebugApplication.onInit`）

1. 写共享数据（存储名 `语音包替换器`）：
   - `目标目录` = `/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v35/files/stage`（私有暂存区）
   - `自动替换开关` = `假`
2. 发显式广播 `rikka.shizuku.intent.action.REQUEST_BINDER`，定向到
   `moe.shizuku.privileged.api / moe.shizuku.manager.receiver.ShizukuReceiver`，
   Bundle 里 `putBinder("binder", K实例)`。日志 tag `WT`：`broadcast sent`。

### 3.2 Shizuku 绑定回调（类 `K`，即 loader 静态 binder）

- `K.onTransact(code=1)`：从 Parcel 读回 `IShizukuService` binder + 包名；
  binder 非空则 `new J(binder, 包名).run()`；为空打印 `binder null`。

### 3.3 以 shell 身份拉起 watcher（类 `J.run`）

- 经 `IShizukuService` binder：
  - `transact(15, …)`：探测/检查服务；
  - `transact(8, …)`：`exec`，参数数组 `["sh", "-c", "setsid /system/bin/sh -c '…watcher…' >/dev/null 2>&1 &"]`，环境变量/工作目录传 null。
- 即 watcher 在 **shell(uid 2000)** 身份下、用 `setsid` 脱离会话后台常驻；App 进程被杀，watcher 子进程仍存活。

### 3.4 watcher 脚本（从 dex 还原，可读版）

```sh
S=/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v35/files/stage
G=/storage/emulated/0/Android/data/com.gaijingames.wtm/files/sound
L=/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v35/files/sync.log
T=$G/.wt_tmp
B=/storage/emulated/0/Download/语音包替换器_备份
P=/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v35/files/watcher.pid

# 防重复启动：pid 存在且进程存活则退出
if [ -f "$P" ]; then kill -0 "$(cat "$P")" 2>/dev/null && exit 0; fi
echo $$ > "$P"
mkdir -p "$S" "$T" "$B" 2>/dev/null
echo "[$(date '+%m-%d %H:%M:%S')] watcher start $$" >> "$L"

while :; do
  for f in "$S"/*.bank; do
    [ -f "$f" ] || continue
    n=${f##*/}
    sz=$(stat -c %s "$f" 2>/dev/null) || continue
    p=$(cat "$S/.$n.size" 2>/dev/null)
    # 大小还在变：记录本次大小，等下一轮再搬
    [ "$sz" = "$p" ] || { echo "$sz" > "$S/.$n.size"; continue; }
    # 先落到临时文件，校验大小一致再覆盖，避免拷到半成品
    cp -f "$f" "$T/$n.part" 2>/dev/null || continue
    [ "$(stat -c %s "$T/$n.part" 2>/dev/null)" = "$sz" ] || { rm -f "$T/$n.part"; continue; }
    touch -r "$f" "$T/$n.part" 2>/dev/null
    # 原文件存在且尚未备份过 → 备份一次
    [ -f "$G/$n" ] && [ ! -f "$B/$n" ] && cp -f "$G/$n" "$B/$n" 2>/dev/null
    # 临时文件改名覆盖目标；mv 失败再 cp 兜底
    if mv -f "$T/$n.part" "$G/$n" 2>/dev/null; then :
    else
      cp -f "$T/$n.part" "$G/$n" 2>/dev/null || { echo "fail $n" >> "$L"; continue; }
      rm -f "$T/$n.part"
    fi
    rm -f "$f" "$S/.$n.size"
    echo "[$(date '+%m-%d %H:%M:%S')] synced $n" >> "$L"
  done
  sleep 2
done
```

### 3.5 App 内复制线程（`rn_1$13.run`）

- 遍历本地包列表，按勾选过滤；包目录下扩展名为 `bank` 的文件；
- 普通 File API 复制到“目标目录”——该值启动时已被改成 stage，所以**这一步只写私有暂存区**；
- 复制完成回主线程贴“成功 / 失败”计数。

### 3.6 数据流

```
母目录 /sdcard/语音包替换器/语音包/<包>/*.bank
        │  App 普通 File API（自身可读、私有 stage 可写）
        ▼
私有暂存 stage/…/files/stage/*.bank
        │  Shizuku shell 身份 watcher 轮询（大小稳定→临时文件→备份→覆盖）
        ▼
游戏 …/com.gaijingames.wtm/files/sound/*.bank
        │  首次覆盖前备份
        ▼
/sdcard/Download/语音包替换器_备份/
```

## 4. 目录与文件清单

| 角色 | 路径 |
|---|---|
| 暂存区 S | `/storage/emulated/0/Android/data/anceer.yuyinbaotihuanqi.v35/files/stage` |
| 游戏目标 G | `/storage/emulated/0/Android/data/com.gaijingames.wtm/files/sound` |
| 日志 L | `…/anceer.yuyinbaotihuanqi.v35/files/sync.log` |
| 临时目录 T | `$G/.wt_tmp`（建在游戏 sound 下，shell 创建） |
| 备份目录 B | `/storage/emulated/0/Download/语音包替换器_备份` |
| PID 文件 P | `…/anceer.yuyinbaotihuanqi.v35/files/watcher.pid` |
| 母目录默认 | `/storage/emulated/0/语音包替换器/语音包` |

> 游戏包名 `com.gaijingames.wtm` 与 `files/sound` 在脚本和默认值里**硬编码**；换游戏要改脚本重新打包。

## 5. 与原版 3.5 的差异

| 维度 | 原版 3.5 | Shizuku 版 |
|---|---|---|
| dex / 类 | 2 dex / 286 类 | 3 dex / 416 类（多出 Shizuku SDK 与 loader/binder 相关） |
| 写游戏目录方式 | 普通 File API 直写目标目录（Android 14 上失败） | 先写私有 stage，再由 Shizuku shell watcher 搬入 |
| Shizuku 集成 | 无 | 内嵌 `ShizukuShellLoader`、`K`(binder 回调)、`J`(exec watcher)、`IShizukuService`  transact |
| 额外权限 | 存储 / 网络 | 多 `moe.shizuku.manager.permission.API_V23` |
| 目标目录默认 | 游戏 `…/wtm/files/sound` | 启动时强制改写为私有 stage |
| 备份 | 无脚本备份 | watcher 首次覆盖前备份原文件到 Download 备份目录 |
| 包名 / 签名 | `anceer.yuyinbaotihuanqi.v35`，debug 证书 | 同包名，同一 debug 证书指纹 |
| 版本号 | 3.5 (code 1) | 3.5 (code 1) |

## 6. 随附「收件人必读.txt」逐条核对

| 说明原文 | 静态核对结论 |
|---|---|
| 原版 3.5 在 11+ 写不进游戏目录 | **属实**（分区存储硬隔离） |
| 目标目录自动改成应用暂存区，再由 Shizuku 后台脚本搬进游戏目录 | **属实**：onInit 写 stage，watcher 搬运 |
| “原版 APK 没改代码逻辑，只改启动写入目标目录、并带一个后台搬运脚本” | **偏差**：除改写默认目录外，还内嵌了整套 Shizuku 绑定 SDK（请求广播、binder 回调、`IShizukuService` transact exec），不是单纯附带一个脚本；业务复制逻辑仍是原 File API |
| 先卸载旧版再安装 | **偏保守**：实测同包名、同签名指纹，可覆盖安装；先卸载清旧设置更稳妥，但并非签名冲突强制要求 |
| 打开一次 App 自动把目标目录设成暂存区 | **属实**（onInit 每次进程启动都重写） |
| 用 rish / MT 终端执行 `/sdcard/Download/语音包替换器_分享包/启动同步.sh` | **与成品不符**：APK 内**不存在该 `.sh` 字符串，也不读外部脚本**；watcher 是 App 绑定 Shizuku 成功后由内嵌代码直接 `exec` 拉起。无需手动跑外部脚本，前提是 Shizuku 已启动并授权本 App |
| “看到『后台同步已启动』就成功” | **与成品不符**：App UI 无此中文提示；成功标志见第 8 节（logcat `WT` 日志 / `sync.log` 记录 / stage 被搬空） |
| 设置里目标目录显示 `…/files/stage` 正常，别改回游戏目录 | **属实**：改回游戏目录本次运行会直写（14 上失败）；且下次启动 onInit 又会被重置回 stage。设置框本身未禁用编辑 |
| 游戏必须重启才生效 | **属实**（游戏进程已加载音频，需重启重载） |
| 原文件首次覆盖前备份到 `Download/语音包替换器_备份` | **基本属实，但有局限**：仅当目标已存在且备份目录中无同名文件时备份**一次**；重复覆盖不会重复备份。若第一次备份到的就已是被改过的文件，后续无法再恢复原始 |
| 手机重启后后台同步停，需重跑第 4 步 | **方向对，做法错**：重启后 watcher(shell 子进程) 与 Shizuku 服务都会失效；应先在 Shizuku 里重新激活服务，再**重开 App** 让它重新发绑定广播、拉起 watcher，而不是去跑外部 `.sh` |
| “本 APK 用新证书签名，和原版不同，必须先卸载” | **不属实**：两版证书 SHA256 指纹相同，同一调试密钥 |

## 7. 风险与隐患

1. **debuggable=true**：调试包，可被 adb 附加调试；正式对外分发应关 debug 重新签名。
2. **targetSdk=10 + 旧存储模型**：在高版本系统上对他人 data 目录仍无效；stage 是自身私有目录所以可写，方案成立依赖 Shizuku shell 权限补位。
3. **watcher 常驻轮询**：`sleep 2` 死循环，setsid 脱离 App；国产 ROM 可能回收 shell 子进程；无前台 Service / 通知保活。
4. **硬编码路径**：游戏包名与 `files/sound` 写死，换游戏/换路径要改脚本重打包。
5. **备份只做一次**：见 6 节局限；建议首次使用前手动再备一份原始 sound 目录。
6. **临时目录残留**：`.wt_tmp` 建在游戏 sound 下，搬运后删 `.part` 但目录本身可能残留。
7. **绑定失败静默**：Shizuku 未安装 / 未授权 / 服务未运行时，广播无人接收，watcher 不启动；App 内没有明显的中文报错或引导，只有 SDK 英文串和 logcat。
8. **明文流量**：`usesCleartextTraffic=true`，清单/下载走 http 也允许。
9. **覆盖安装保留旧设置**：共享数据键与原版一致（`语音包替换器`），源目录 / 清单地址 / 已选包勾选会沿用旧值；目标目录被强制改 stage。
10. **权限面**：申请了 `MANAGE_EXTERNAL_STORAGE` + Shizuku shell 执行能力，等价于可在 shell 权限下读写外部存储；分发前应知悉该权限范围。

## 8. 真机验证建议（不依赖说明里的外部脚本）

1. 先装好并启动 **Shizuku**（按其要求 adb/rish 激活，版本 ≥ v12.0.0），在 Shizuku 授权列表里允许本应用。
2. 安装本 APK 后打开一次；用 logcat 过滤 tag `WT`，应依次看到 `broadcast sent` → `ontransact` → `J.run`。
3. 查看日志文件 `…/files/sync.log`：出现 `watcher start <pid>` 即 watcher 已起；搬进文件后出现 `synced <文件名>`。
4. 选包点“手动同名覆盖替换”后，stage 目录里的 `.bank` 应在数秒内被搬空（watcher 每 2 秒一轮，且需大小稳定一轮）。
5. 核对 `Download/语音包替换器_备份/` 是否留有原始 `.bank`；确认后彻底杀掉战争雷霆再启动，验证语音生效。
6. 若 stage 有文件但一直没搬进游戏：先确认 Shizuku 服务在运行、本应用已授权；再查 `sync.log` 是否有 `fail` 记录。

## 9. 待确认项

- watcher `transact(15)` 的确切语义（探测/权限检查）需对照 Shizuku `IShizukuService` AIDL 进一步确认；不影响搬运主链路判断。
- 真机上 Shizuku 授权弹窗时机、ROM 对 shell 子进程的回收策略，需上机实测。
- 游戏真实语音目录是否就是 `com.gaijingames.wtm/files/sound`，建议在 MT/Shizuku shell 里 `ls` 核对后再批量覆盖。
