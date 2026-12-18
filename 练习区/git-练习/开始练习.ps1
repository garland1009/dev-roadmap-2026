# Git 练习沙盒：一键搭建
# 用法：powershell -ExecutionPolicy Bypass -File 开始练习.ps1

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot 'sandbox'

if (Test-Path $root) {
  Write-Host '沙盒已存在，将清空并重建。' -ForegroundColor Yellow
  Remove-Item -Recurse -Force $root
}
New-Item -ItemType Directory -Path $root | Out-Null
Set-Location $root

# 远端裸仓库（模拟 GitHub）
git init --bare remote.git | Out-Null

git init -b main | Out-Null
git config user.name '练习者'
git config user.email 'practice@example.com'

# 忽略沙盒内的远端仓库和克隆副本，避免它们污染工作区状态
@('remote.git/', 'my-clone/') | Set-Content -Encoding UTF8 .gitignore

@('# Git 练习沙盒', '', '这个仓库只用来练 Git，坏了直接删。') | Set-Content -Encoding UTF8 README.md
@('原始内容', '原始内容', '原始内容') | Set-Content -Encoding UTF8 notes.txt
git add .
git commit -m 'chore: 初始化练习沙盒' | Out-Null

# feature 分支上的提交
git switch -c feat/greeting | Out-Null
'hello from feature' | Set-Content -Encoding UTF8 hello.txt
git add hello.txt
git commit -m 'feat: 新增 hello.txt' | Out-Null

# 回到 main
git switch main | Out-Null
'main 版本的内容' | Set-Content -Encoding UTF8 conflict.txt
git add conflict.txt
git commit -m 'chore: main 侧新增 conflict.txt' | Out-Null

# 在 feature 分支上改同一个文件 -> 制造冲突素材
git switch feat/greeting | Out-Null
'feature 版本的内容' | Set-Content -Encoding UTF8 conflict.txt
git add conflict.txt
git commit -m 'feat: feature 侧修改 conflict.txt' | Out-Null
git switch main | Out-Null

# 一处未提交的改动，给第 3、4 题用
Add-Content -Encoding UTF8 notes.txt '这是一行未暂存的改动'

git remote add origin remote.git
git push -u origin main | Out-Null

Write-Host ''
Write-Host '沙盒已就绪。' -ForegroundColor Green
Write-Host ('目录：' + $root)
Write-Host ''
Write-Host '接下来：'
Write-Host '  1) 打开 练习清单.md，从第 1 题开始'
Write-Host '  2) 每题都动手敲命令，不要只读'
Write-Host '  3) 全部做完后在上一级目录跑 检查答案.ps1'
Write-Host ''
