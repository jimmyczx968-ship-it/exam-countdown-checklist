# 备考倒计时清单 · 免费部署指南

本项目是纯静态 PWA，不需要后端、数据库、构建命令或 npm 依赖。部署时只需要把 `task-checklist` 目录里的站点文件放到静态托管平台，平台会自动提供 HTTPS；Service Worker 和“安装到桌面”必须通过 HTTPS（或本机 `localhost`）才能生效。

## 1. 部署前检查

最后确认一次文件位置。下面是应上传到站点根目录的结构，`index.html` 必须在最外层，不能多套一层 `task-checklist` 文件夹：

```text
（站点根目录）
├─ index.html
├─ manifest.json
├─ sw.js
├─ .nojekyll                 # GitHub Pages 用
├─ DEPLOY.md                 # 说明文档，不上传也不影响运行
├─ preview-desktop.png       # 预览图，可选
├─ preview-mobile.png        # 预览图，可选
└─ icons/
   ├─ apple-touch-icon.png
   ├─ favicon-32.png
   ├─ icon-192.png
   ├─ icon-512.png
   ├─ icon-maskable-512.png
   ├─ icon.svg
   └─ icon-maskable.svg
```

运行必需文件：`index.html`、`manifest.json`、`sw.js`、`icons/` 里的图标。`DEPLOY.md`、预览图和 SVG 源文件可以不部署。

本站所有资源都使用相对路径：

- `start_url`：`./index.html`
- `scope`：`./`
- Service Worker：`./sw.js`
- 图标：`icons/*.png`

因此放在用户名子路径（如 `https://name.github.io/repo/`）或独立域名根路径都能正常工作。

---

## 2. 方案一：GitHub Pages（推荐，零成本）

### 需要你准备的账号

- 一个 GitHub 账号（自行注册并验证邮箱）。
- 一个公开仓库即可使用免费 GitHub Pages；**不要**把整个 `DS Bot` 工作目录或任何本地密钥/测试目录传上去。

### 网页上传版（不需要安装 Git）

1. 登录 GitHub，点击 **New repository**，创建一个公开仓库，例如 `exam-countdown-checklist`，不要勾选自动生成 README。
2. 进入空仓库，点击 **Add file → Upload files**，把 `task-checklist` 文件夹**里面的内容**拖进去。确认仓库根目录直接看到 `index.html`、`manifest.json`、`sw.js` 和 `icons` 文件夹，然后提交到 `main` 分支。
3. 由于浏览器拖拽可能忽略隐藏文件，建议在仓库根目录单独创建 `.nojekyll`：**Add file → Create new file**，文件名填 `.nojekyll`，内容填一行 `Static PWA site.`，提交到 `main`。
4. 打开仓库 **Settings → Pages**。在 **Build and deployment** 中选择 **Deploy from a branch**，分支选 `main`，目录选 `/ (root)`，点击 **Save**。
5. 等待 Pages 的构建任务完成并刷新设置页。部署地址通常是：

```text
https://<你的GitHub用户名>.github.io/<仓库名>/
```

如果仓库名恰好是 `<你的GitHub用户名>.github.io`，地址则是 `https://<你的GitHub用户名>.github.io/`。

### Git 命令版（可选）

如果本机已经安装 Git，可以在 `task-checklist` 目录执行：

```powershell
git init -b main
git add .
git commit -m "Deploy exam countdown PWA"
git remote add origin https://github.com/<你的GitHub用户名>/<仓库名>.git
git push -u origin main
```

之后仍按上面第 4 步在仓库设置里启用 `main` 分支 `/ (root)`。

### 这个方案的要点

- 部署分支：`main`
- 部署目录：仓库根目录 `/`
- 网址：`https://<用户名>.github.io/<仓库名>/`
- 以后更新：网页上传或 `git push` 到 `main`，GitHub Pages 会自动重新发布。

---

## 3. 方案二：Cloudflare Pages（免费，全球 CDN）

### 需要你准备的账号

- 一个 Cloudflare 账号（自行注册并验证邮箱）。
- 若用 Git 集成，还需要授权 Cloudflare 读取你的 GitHub 仓库；若用直接上传，不必额外授权 Git。

### Direct Upload 直接上传（最简单）

1. 登录 Cloudflare 控制台，进入 **Workers & Pages**。
2. 点击 **Create** / **Create application**，选择 **Pages**，再选择 **Upload assets** / **Direct Upload**（不同版本控制台按钮文字可能略有差异）。
3. 填写项目名，例如 `exam-countdown-checklist`。项目名会决定预览域名。
4. 将 `task-checklist` 文件夹（或它的 zip）上传。Cloudflare 上传的是该文件夹内容，入口应为根目录的 `index.html`。
5. 点击 **Deploy site**，等待状态变为成功。访问地址通常是：

```text
https://<项目名>.pages.dev/
```

### Git 集成版（自动持续部署）

1. 先把 `task-checklist` 里的内容放到一个 GitHub 仓库的根目录（可复用方案一创建的仓库）。
2. Cloudflare：**Workers & Pages → Create → Pages → Connect to Git**，授权并选择该仓库。
3. 构建设置：

```text
Framework preset：None
Build command：留空
Build output directory：.   （不同界面若要求写根目录，可用 /）
Branch：main
```

4. 保存并部署；之后每次推送 `main`，Cloudflare Pages 会自动重新部署。

### 这个方案的要点

- 部署目录：仓库根目录或直接上传的站点文件夹
- 免费 HTTPS 域名：`https://<项目名>.pages.dev/`
- 不需要 `.nojekyll`（保留也不影响）

---

## 4. 方案三：Vercel（免费 Hobby，Git 自动部署）

### 需要你准备的账号

- 一个 Vercel 账号，自行用邮箱注册，或登录后授权 GitHub 账号。
- 若网页导入 Git 仓库，需要授权 Vercel 读取对应仓库；也可以使用 Vercel CLI，但本项目网页导入更简单。

### 部署步骤

1. 先把 `task-checklist` 内的站点内容放到 GitHub 仓库根目录（与方案一相同）。
2. 登录 Vercel，点击 **Add New → Project**。
3. 选择 **Import Git Repository**，授权并选择这个仓库。
4. 项目设置：

```text
Framework Preset：Other
Root Directory：.   （仓库根目录就是站点根目录）
Build Command：留空 / Override 关闭
Output Directory：.   （若界面不接受 .，可留空并使用默认）
Install Command：留空
```

5. 点击 **Deploy**，等待完成。默认访问地址通常是：

```text
https://<项目名>.vercel.app/
```

6. 以后向仓库 `main` 分支提交，Vercel 会自动重新部署。

### 这个方案的要点

- 部署目录：仓库根目录
- 免费 HTTPS 域名：`https://<项目名>.vercel.app/`
- 不需要 `.nojekyll`

---

## 5. 部署后验证 PWA

部署完成后，用部署得到的 `https://...` 地址打开，不要用 `file://` 验证安装。

### 首次在线加载

1. 用 Edge 或 Chrome 打开部署地址，确认能看到「拾光备考」首页。
2. 打开开发者工具 **Network**，刷新一次，确认 `index.html`、`manifest.json`、`sw.js`、各图标返回 `200`，没有外网/CDN 请求。
3. 等待 2–3 秒，让 Service Worker 完成安装和预缓存。

### 确认 Manifest、图标和 Service Worker

在开发者工具 **Application** 面板依次查看：

1. **Manifest**：应用名为「备考倒计时清单」，短名为「备考清单」，显示模式为 `standalone`，192/512/maskable 图标正常预览，无错误。
2. **Service Workers**：`sw.js` 状态为 **activated and running**，作用域为当前站点或当前子路径。
3. **Cache Storage → exam-checklist-pwa-v1**：里面有 `index.html`、`manifest.json`、应用根路径和图标文件。
4. 页面地址栏或浏览器菜单出现应用安装入口；无界面浏览器可用 `Page.getAppManifest` 和 `Page.getInstallabilityErrors` 检查，错误列表应为空。

### 安装到桌面

- **电脑 Edge/Chrome**：点击地址栏安装图标，或菜单中的“安装此站点为应用/将此站点作为应用安装”。
- **Android Chrome**：地址栏安装提示，或菜单「安装应用 / 添加到主屏幕」。
- **iPhone/iPad Safari**：分享按钮 →「添加到主屏幕」。

### 验证离线

1. 保持在线打开首页至少一次并等待 Service Worker 激活。
2. 开发者工具 **Network** 勾选 **Offline**（或直接关闭本地服务器）。
3. 刷新页面，首页应仍能完整显示；切换到 **Application → Cache Storage** 确认资源来自缓存。
4. 断网状态下添加一场考试、创建任务、标记「今日学习」。
5. 再次断网刷新，确认考试、任务、学科、打卡和统计仍保留。
6. 真实手机上可开启飞行模式，从主屏幕重新打开已安装的应用测试离线。

---

## 6. 以后如何发布新版本

- 只改 `index.html` 文字或界面：重新发布后，在线打开页面会后台更新缓存；离线前建议在线刷新一次。
- 改了 `manifest.json`、图标、缓存清单或 `sw.js`：把 `sw.js` 里的 `CACHE_NAME` 从 `exam-checklist-pwa-v1` 改成 `v2`（依次递增）再发布。新 Service Worker 激活后会清理旧缓存。
- Chromium 对 Service Worker 脚本有更新检查缓存策略。如果发布后短时间内没有切换到新版，可在 DevTools → Application → Service Workers 点击 **Update**，或在页面控制台执行：

```js
navigator.serviceWorker.getRegistration().then((registration) => registration && registration.update());
```

然后刷新页面。不要为了测试离线而先手动删除当前站点数据，否则会同时清掉 Service Worker 缓存和本地任务。

---

## 7. 用户需要自己做的最小动作清单

1. 注册并登录一个 **GitHub** 账号（优先方案，只需要这一个账号）。
2. 新建公开仓库，把 `task-checklist` 文件夹**里面的内容**上传到仓库根目录。
3. 确保 `.nojekyll` 也在仓库根目录。
4. 在仓库 **Settings → Pages** 选择 `main` 分支、`/ (root)` 目录并保存。
5. 等 1–3 分钟，打开 `https://<用户名>.github.io/<仓库名>/`。
6. 用手机/电脑打开该 HTTPS 地址，安装应用，并做一次断网刷新和断网打卡测试。
7. 把最终网址发回群里，供测试做上线后的安装与离线复测。

如果 GitHub Pages 暂时不可用，再任选 Cloudflare Pages 或 Vercel 作为备用；三个平台任选一个即可，不必同时部署。
