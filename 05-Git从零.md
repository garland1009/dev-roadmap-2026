# 05 · Git 从零到够用（零基础版）

> 这份文档的目标不是教你"成为 Git 专家"，是让你**不被 Git 卡住**：能安全地写代码、留住历史、把作品放到 GitHub 上给面试官看。
> 配一个沙盒练习：`练习区/git-练习/`，练坏了不伤真仓库。

## 一、先建立心智模型：Git 就三个区

```
你的工作区            暂存区              本地仓库              远程仓库
(你正在改的文件)  →  git add  →  (下次提交打包)  →  git commit  →  (历史库)  →  git push  →  GitHub
```

**只有四句话要记**：
1. 你在**工作区**改文件
2. `git add` = "这版我要了，放进暂存区"
3. `git commit` = "把暂存区打包成一个版本，永久保存"
4. `git push` = "把本地历史上传到 GitHub"

**commit 是你唯一的保险**。写坏代码了、让 AI 改崩了，只要 commit 过，就能退回去。

## 二、只需要这 8 个命令

| 命令 | 干什么 | 什么时候用 |
|---|---|---|
| `git status` | 看当前状态（改了啥、有没有待提交） | 每 5 分钟看一次 |
| `git add <文件>` | 把改动放进暂存区 | 改完一批就 add |
| `git commit -m "说明"` | 打包成一个版本 | add 完就 commit |
| `git log --oneline` | 看历史版本列表 | 想知道改过啥 |
| `git diff` | 看还没 add 的改动 | commit 前确认 |
| `git switch -c <分支名>` | 新建并切到分支 | 开始一个新功能 |
| `git switch <分支名>` | 切回别的分支 | 切回 main |
| `git push` | 上传到 GitHub | 每天结束时 |

**剩下的一切都是这 8 个的组合**。忘掉 `rebase`、`cherry-pick`、`stash` 这些，等真的需要时再学——零基础阶段碰它们只会制造事故。

## 三、日常流程（背下来）

```
① git status          看看现状
② 改代码
③ git diff            检查我改的
④ git add .           全放进暂存区
⑤ git commit -m "xxx" 存一个版本
⑥ git push            上传
```

**提交粒度铁律**：一次 commit 只做一件事。
- ✅ `feat: 新增待办工具的 add 命令`
- ❌ `更新了一堆东西`（一周后你会完全不知道改了什么）

## 四、怎么撤销（最容易出事故的地方）

| 你干了什么 | 怎么撤销 | 注意 |
|---|---|---|
| 改了文件，还没 add，想扔掉改动 | `git restore <文件>` | **不可恢复**，改前先看一眼 `git diff` |
| add 了，但不想提交 | `git restore --staged <文件>` | 文件内容不变，只是退出暂存区 |
| commit 了，想反悔但保留改动 | `git reset --soft HEAD~1` | 安全，改动回到暂存区 |
| commit 了，改动不要了 | `git reset --hard HEAD~1` | **危险**，改动永久消失 |
| 已经 push 了，想撤销 | `git revert <commit>` | 生成一个"反着做"的新提交，最安全 |

**默认原则**：不确定就用 `git restore`（丢弃）和 `git reset --soft`（保留），**永远别随手用 `--hard`**。

## 五、你会遇到的 8 个报错

| 报错 | 原因 | 解法 |
|---|---|---|
| `Please tell me who you are` | 没配身份 | 见下面"第一次配置" |
| `nothing to commit, working tree clean` | 没改动，或已提交过 | 正常，不是错误 |
| `fatal: not a git repository` | 不在仓库目录 | `cd` 到仓库根目录，或 `git init` |
| `Updates were rejected` | 远程有你没拉取的新提交 | `git pull` 再 `git push` |
| `Your branch is ahead of 'origin/main'` | 提交了没推送 | `git push` |
| `CONFLICT (content): Merge conflict` | 两边改了同一处 | 见下面"冲突处理" |
| `error: pathspec 'xxx' did not match any file(s)` | 文件名打错 | `git status` 看真实文件名 |
| `could not read Username` / `Permission denied` | 没登录 GitHub | 见下面"推送到 GitHub" |

## 六、第一次配置（只做一次，5 分钟）

```powershell
git config --global user.name "你的名字"
git config --global user.email "你的真实邮箱@example.com"
git config --global init.defaultBranch main
```

> 邮箱必须是你能收信的、能被 GitHub 识别的。GitHub 用邮箱把提交归属到你的账号，
> 会展示在个人主页上——这直接影响你求职时的可信度。
> 不想公开真实邮箱的话，GitHub 设置里可以加一个 `xxxx+github@users.noreply.github.com`。

## 七、注册 GitHub 账号 + 推到 GitHub（一次性打通）

### 第 1 步：注册 GitHub 账号（还没注册就现在做）

1. 浏览器打开 `github.com/join`
2. 填用户名（会出现在你的作品链接上，取专业一点的，别用中文）
3. 填你常用的个人邮箱（**别用公司邮箱**）
4. 设密码 → 收验证邮件 → 点验证
5. 进设置 → 开启两步验证（手机 App 扫码那种）

> 你的 GitHub 主页（github.com/你的用户名）就是你的**求职作品集首页**。
> 面试官会点进去看你的提交记录、项目 README、代码质量。**从现在开始就在累积它。**

### 第 2 步：建仓库并推送

**方式 A：网页 + 命令行（最简单）**

**方式 A：网页 + 命令行（最简单）**
1. 浏览器打开 github.com → New repository → 命名 `dev-roadmap-2026` → **不要勾** Add README → Create
2. 在项目目录里执行：

```powershell
git remote add origin https://github.com/你的用户名/dev-roadmap-2026.git
git push -u origin main
```

3. 推送时浏览器会弹出 GitHub 授权窗口，登录并同意即可。

**方式 B：GitHub Desktop（有界面，适合零基础）**
命令行登录让你难受的话，装一个 GitHub Desktop，图形界面点几下就能建仓库和 push。

## 七-B · 不想用命令行？用 VS Code 图形界面做 Git

> 命令行对零基础不友好，VS Code 的源代码管理面板能覆盖你 90% 的日常操作。
> **两个方法都学**：图形界面用来做日常提交（快、不会输错），命令行用来理解原理和救场。

| 你要做的 | 图形界面怎么点（VS Code 左侧第三个图标） |
|---|---|
| 看当前状态 | 源代码管理面板顶部会显示"更改 N 个文件"，点文件名前的 **+** 就是 `git add` |
| 暂存全部 | 鼠标悬停在"更改"那一行 → 点 **+**（全部暂存） |
| 提交 | 上方输入框写说明 → 点 **✓ 提交**（等同 `git commit -m`） |
| 看改动 | 点文件名 → 右侧显示左右对比，左边红色是删除、右边绿色是新增 |
| 撤销未暂存的改动 | 在"更改"区悬停文件 → 点 **撤销更改**（等同 `git restore`） |
| 新建分支 | 右下角状态栏点当前分支名 → "创建新分支" |
| 切换分支 | 同上，点分支名选要切的 |
| 推送 | 源代码管理面板右下角 **同步更改**，或状态栏的 `⇅` 箭头 |

**练习清单里的 12 题，每题都能用这套界面做完**——先别背命令，先把界面玩熟。

## 八、冲突怎么处理（会这一招就够）

冲突时文件里会出现这样的标记：

```
<<<<<<< HEAD
你当前的版本
=======
对方的版本
>>>>>>> feature/xxx
```

处理流程：
1. 决定保留哪个版本（把不要的那段删掉，**包括 `<<<<<<<` `=======` `>>>>>>>` 三行标记本身**）
2. `git add <该文件>`
3. `git commit -m "解决冲突"`

练习清单的加分题会制造一次真实冲突让你练手。

## 九、和 AI 协作时的 Git 率为

1. **每次让 AI 改代码前，先 `git status`**，确保工作区干净——脏工作区会让 diff 评审失真
2. **AI 改完，先 `git diff` 逐行读，再 commit**。看不懂的代码不进主干
3. **一个功能一个分支**：`git switch -c feat/todo-cli`，做完合并回 main
4. **commit message 写"为什么"**：
   - ❌ `fix bug`
   - ✅ `fix: 空任务名时未提示就退出（对应验收标准第 6 条）`
5. **每周把学习日志也 commit 一次**——三个月的 commit 记录就是你的成长证据

## 十、现在去练

```powershell
cd 练习区/git-练习
powershell -ExecutionPolicy Bypass -File 开始练习.ps1
```

然后照着 `练习清单.md` 里的 12 题做，做完跑一次：

```powershell
powershell -ExecutionPolicy Bypass -File 检查答案.ps1
```

**12 题全绿 = Git 这道坎过了**，直接进入阶段 1 写代码。

## 十一、只用 GitHub 就够了

- **面试官用 GitHub**，作品集链接发出去，对方默认打开的就是 GitHub
- 国内访问不稳是 GitHub 的老问题，但你**只需要面试前能演示**；真打不开可以补一张演示视频
- 你的 GitHub 账号从现在开始累积提交记录，**三个月的 commit 记录比简历更能证明你在干活**

**唯一要做的额外动作**：把提交署名邮箱改成你 GitHub 账号里的那个邮箱，否则提交不会归属到你名下。

```powershell
git config --global user.email "你在 GitHub 注册时用的邮箱"
```

（国内还有别的代码托管平台，但对你现在的目标不是必需，先把 GitHub 这一个用熟。）
