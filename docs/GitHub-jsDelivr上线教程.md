# GitHub + jsDelivr 托管语音包上线教程（配合「语音包替换器」在线窗口）

> ⚠️ **备选方案（当前未采用）**：最终选回 **Gitee**，上线步骤见 `Gitee上线教程.md`。本文件仅在需要境外备选时留档；GitHub/jsDelivr 为境外公益节点，国内网速慢时不优先。

> 方案：语音包 zip 和清单 txt 放到 **GitHub 公开仓库**，App 内通过 **jsDelivr CDN** 静态直链拉清单、下载 zip。资源由你本人单向维护，不需要用户注册或上传。
>
> 已确认：单包几个 MB，满足 jsDelivr 单文件 ≤20MB、GitHub 浏览器上传 ≤25MB 的限制。

## 0. 先知道的硬规则

- **仓库必须 Public（公开）**。私有仓库 jsDelivr 取不到文件。
- 文件必须放进**仓库目录**；**不要挂到 Release 附件**——jsDelivr 不加速 Release assets。
- 大小限制：
  - jsDelivr 加速：单文件 **≤20MB**（GitHub 来源默认上限）。
  - GitHub 浏览器网页上传：单文件 **≤25MB**；git push 50MB 警告、100MB 硬拦。
  - 你的包控制在 20MB 以内最稳。
- 直链走 jsDelivr 国内节点，公益免费 CDN，**不承诺长期 SLA**，国内访问偶有波动；GitHub 注册/网页上传在国内可能需要稳定网络环境。
- jsDelivr 按 commit 缓存，改完文件后有几分钟延迟才刷新。

## 1. 注册 / 登录 GitHub

1. 打开 `https://github.com`，Sign up 用邮箱注册并完成邮箱验证；已有账号直接 Sign in。
2. 登录后进主页。

## 2. 新建公开仓库

1. 右上角「+」→「New repository」。
2. 填写：
   - Repository name：`voice-packs`（英文小写、连字符）。
   - **Visibility：选 Public**（关键，选错 jsDelivr 取不到）。
   - 勾选「Add a README file」方便直接在网页建目录和文件。
3. 点「Create repository」。
4. 记下两个信息：
   - 你的 **GitHub 用户名**（仓库地址 `github.com/<用户名>/voice-packs` 里的 `<用户名>`）。
   - **默认分支名**（仓库主页分支标签，新仓库一般是 `main`）。

## 3. 仓库目录结构

```
voice-packs/
├── README.md          # 建仓自带
├── manifest.txt       # 在线清单（App 拉的就是这个）
└── packs/
    ├── xxx-pack-v1.zip
    └── xxx-pack2-v1.zip
```

- `manifest.txt`：清单，每行一个语音包。
- `packs/`：放所有语音包 zip。

## 4. 上传语音包 zip（网页方式，不用 git）

1. 进仓库 → 「Add file」→「Create new file」，文件名填 `packs/.keep`，点「Commit changes」，先把 `packs` 目录建出来。
2. 再「Add file」→「Upload files」，把打包好的 zip 拖进 `packs` 目录（进入 `packs` 目录后再上传），填提交说明，Commit。
3. zip 内部规范（和 App 母目录叶子包规则对齐）：
   - 解压后得到**一个叶子包文件夹**（文件夹名 = 包昵称），里面**只放文件，不再嵌套子文件夹**。
   - 包内：信息 TXT（`键:值` 或 `键=值`）+ `.bank`（参与替换）+ `.mp3`（仅试听）。
   - 打包时 zip 根目录就是包文件夹，不要多套一层目录。

## 5. 编写清单 manifest.txt

1. 仓库根目录「Add file」→「Create new file」，文件名填 `manifest.txt`。
2. 每行一条，字段用 `|` 分隔，顺序固定：

```
# 开头是注释行，空行忽略；字段顺序：名称|简介|版本|大小|下载地址
某某语音包|集结/推进/撤退/报点语音|v1.0|2.4 MB|https://cdn.jsdelivr.net/gh/<用户名>/voice-packs@main/packs/xxx-pack-v1.zip
某某语音包|守点/报点/求援语音|v1.0|1.8 MB|https://cdn.jsdelivr.net/gh/<用户名>/voice-packs@main/packs/xxx-pack2-v1.zip
```

字段说明：

| 顺序 | 字段 | 说明 |
|---|---|---|
| 1 | 名称 | 列表主标题，必填 |
| 2 | 简介 | 一行说明，可空（留空写 ` - `） |
| 3 | 版本 | 版本号，可空 |
| 4 | 大小 | 展示用大小，可空 |
| 5 | 下载地址 | zip 的 jsDelivr 直链，必填 |

3. Commit 保存。

## 6. jsDelivr 直链格式

手拼（`<用户名>`、`main`、路径换成你自己的）：

- 清单直链：
  `https://cdn.jsdelivr.net/gh/<用户名>/voice-packs@main/manifest.txt`
- zip 直链：
  `https://cdn.jsdelivr.net/gh/<用户名>/voice-packs@main/packs/<zip文件名>.zip`

也可以在 `https://www.jsdelivr.com/github` 输入仓库地址，浏览到文件后复制 jsDelivr 链接核对格式。

> `@main` 是分支名；如果你的默认分支是 `master`，改成 `@master`。想用固定版本不怕缓存变动，可打 tag 或填 commit SHA 替换 `main`。

## 7. 填回 App 源码

打开 `在线窗口.t`，把顶部成员变量里的占位地址换成你的清单 jsDelivr 直链：

```
变量 清单地址 : 文本 = "https://cdn.jsdelivr.net/gh/<用户名>/voice-packs@main/manifest.txt"
```

重新编译安装。进在线窗口能拉到清单、列出条目，即接通成功。

## 8. 日常更新流程

1. 按第 4 节规范打包新 zip，上传到 `packs/` 并拿到 jsDelivr 直链。
2. 编辑 `manifest.txt`，加一行（或改旧行的版本/大小/直链），Commit。
3. 等几分钟缓存过期，App 重新进在线窗口拉清单即可看到新包；旧包更新时改对应行即可，不用改 App。

## 9. 可选：命令行 git 推送（包多了再用）

```bash
git clone https://github.com/<用户名>/voice-packs.git
cd voice-packs
# 放好 zip 和 manifest.txt 后
git add .
git commit -m "上传语音包 xxx"
git push
```

- HTTPS 推送密码用 **Personal Access Token（个人访问令牌）**，不是账号密码；令牌在 GitHub → Settings → Developer settings → Personal access tokens 生成，勾选 `repo` 权限。
- 单文件 >100MB 会被 GitHub 硬拦；jsDelivr 侧 >20MB 不加速。

## 10. 常见问题

- **在线页提示「清单加载失败」**：先在手机浏览器直接打开清单 jsDelivr 链接，看能不能显示文本；打不开先核对仓库是否 Public、用户名/仓库名/分支名/路径是否拼对，或刚 Commit 还在缓存期。
- **清单能出但下载失败**：检查该条 zip 的 jsDelivr 链接在浏览器能否直接下载；确认 zip 已在 `packs/` 目录、文件名和清单一致，且没挂到 Release。
- **下载了解压失败**：zip 内多套了一层目录，或包里又嵌套子文件夹；按第 4 节重新打包。
- **链接能开但下载很慢/打不开**：jsDelivr 公益节点波动，可稍后再试；长期稳定需求再考虑国内对象存储。
- **改了清单 App 没变**：CDN 缓存几分钟，等一会或重进在线窗口再拉。
