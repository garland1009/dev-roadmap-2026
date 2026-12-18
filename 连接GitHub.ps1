# 把本地仓库连到你的 GitHub 仓库
# 用法 1（推荐）：把地址填在下面引号里，然后运行本脚本
# 用法 2：powershell -ExecutionPolicy Bypass -File 连接GitHub.ps1 "https://github.com/你的用户名/dev-roadmap-2026.git"

param([string]$仓库地址 = '')

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
Set-Location $root

if (-not $仓库地址) {
  Write-Host ''
  Write-Host '  请把 GitHub 仓库地址填进脚本第 7 行，或用参数传进来：' -ForegroundColor Yellow
  Write-Host '    powershell -ExecutionPolicy Bypass -File 连接GitHub.ps1 "https://github.com/用户名/dev-roadmap-2026.git"' -ForegroundColor White
  Write-Host ''
  exit 0
}

if ($仓库地址 -notmatch '^https://github\.com/[^/]+/[^/]+(\.git)?$') {
  Write-Host ''
  Write-Host ('  地址格式不对：' + $仓库地址) -ForegroundColor Red
  Write-Host '  正确长这样：https://github.com/你的用户名/dev-roadmap-2026.git' -ForegroundColor Yellow
  Write-Host ''
  exit 1
}

Write-Host ''
Write-Host '  1. 设置远端地址' -ForegroundColor Cyan
$existing = (git remote 2>$null) -join ' '
if ($existing -like '*origin*') {
  git remote set-url origin $仓库地址 | Out-Null
  Write-Host '     origin 已更新' -ForegroundColor Green
} else {
  git remote add origin $仓库地址 | Out-Null
  Write-Host '     origin 已添加' -ForegroundColor Green
}
Write-Host ('     origin -> ' + (git remote get-url origin)) -ForegroundColor DarkGray

Write-Host ''
Write-Host '  2. 推送前最后检查' -ForegroundColor Cyan
$count = (git log --oneline | Measure-Object -Line).Lines
Write-Host ('     待推送提交：' + $count + ' 条') -ForegroundColor DarkGray
$mail = (git config --global user.email)
if ($mail -and $mail.Contains('@')) {
  Write-Host ('     提交署名：' + $mail) -ForegroundColor DarkGray
} else {
  Write-Host '     警告：提交邮箱不是合法邮箱，GitHub 不会把提交算到你名下' -ForegroundColor Yellow
}

Write-Host ''
Write-Host '  3. 现在执行推送（浏览器会弹出 GitHub 授权窗口，登录并同意）' -ForegroundColor Cyan
Write-Host ''
Write-Host '     git push -u origin main' -ForegroundColor White
Write-Host ''
Write-Host '  推送成功的标志：' -ForegroundColor DarkGray
Write-Host '     git status  显示 "Your branch is up to date with origin/main"' -ForegroundColor DarkGray
Write-Host ''
Write-Host '  4. 仓库要设为公开，否则面试官看不到：' -ForegroundColor DarkGray
Write-Host '     打开 GitHub 仓库页 -> Settings -> General -> Danger Zone -> Change visibility -> Public' -ForegroundColor DarkGray
Write-Host ''
