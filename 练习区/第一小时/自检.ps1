# 第一小时 · 环境自检
# 用法：powershell -ExecutionPolicy Bypass -File 自检.ps1

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)

function Get-FirstLine([string]$command) {
  $raw = (Invoke-Expression $command 2>&1 | Out-String)
  $lines = @($raw -split "\r?\n" | Where-Object { $_.Trim() -ne '' })
  if ($lines.Count -gt 0) { return $lines[0].Trim() }
  return ''
}

Write-Host ''
Write-Host '  第一小时 · 环境自检' -ForegroundColor Cyan
Write-Host '  =========================' -ForegroundColor Cyan
Write-Host ('  项目根目录：' + $root) -ForegroundColor DarkGray

Write-Host ''
Write-Host '[ 1 ] 工具链' -ForegroundColor White
$tools = @(
  @{ name = 'Git';     cmd = 'git --version' },
  @{ name = 'Node.js'; cmd = 'node --version' },
  @{ name = 'npm';     cmd = 'npm --version' },
  @{ name = 'Python';  cmd = 'python --version' },
  @{ name = 'VS Code'; cmd = 'code --version' }
)
foreach ($t in $tools) {
  $out = Get-FirstLine $t.cmd
  if ($out) { Write-Host ('  OK   ' + $t.name.PadRight(9) + ' ' + $out) -ForegroundColor Green }
  else { Write-Host ('  缺失 ' + $t.name.PadRight(9) + ' 没找到') -ForegroundColor Red }
}

Write-Host ''
Write-Host '[ 2 ] 项目文件' -ForegroundColor White
$files = @('README.md','05-Git从零.md','06-电脑基础速成.md','03-进度表.md','02-学习日志.md','练习区\git-练习\开始练习.ps1','07-第一小时操作卡.md')
foreach ($f in $files) {
  $p = Join-Path $root $f
  if (Test-Path $p) { Write-Host ('  OK   ' + $f) -ForegroundColor Green }
  else { Write-Host ('  缺失 ' + $f) -ForegroundColor Red }
}

Write-Host ''
Write-Host '[ 3 ] Git 状态' -ForegroundColor White
Set-Location $root
$inside = Get-FirstLine 'git rev-parse --is-inside-work-tree'
if ($inside -eq 'true') {
  Write-Host '  OK   这是一个 Git 仓库' -ForegroundColor Green
  Write-Host ('       当前分支：' + (Get-FirstLine 'git branch --show-current'))
  $count = (git log --oneline | Measure-Object -Line).Lines
  Write-Host ('       提交数量：' + $count)
  $remote = (git remote -v 2>$null | Select-Object -First 1)
  if ($remote) { Write-Host ('       远端：' + $remote) -ForegroundColor Green }
  else { Write-Host '       远端：还没连 GitHub（步骤 3 要做）' -ForegroundColor Yellow }
} else {
  Write-Host '  缺失 这还不是一个 Git 仓库' -ForegroundColor Red
}

Write-Host ''
Write-Host '[ 4 ] Git 身份' -ForegroundColor White
$name = (git config --global user.name 2>$null)
$mail = (git config --global user.email 2>$null)
if ($name) { Write-Host ('  OK   user.name  = ' + $name) -ForegroundColor Green }
else { Write-Host '  缺失 user.name 没设置' -ForegroundColor Red }
if ($mail -and $mail.Contains('@')) {
  Write-Host ('  OK   user.email = ' + $mail) -ForegroundColor Green
} else {
  Write-Host ('  需改 user.email = ' + $mail + '  这不是邮箱，GitHub 无法归属你的提交') -ForegroundColor Yellow
}

Write-Host ''
Write-Host '[ 5 ] Git 练习沙盒' -ForegroundColor White
$sandbox = Join-Path $root '练习区\git-练习\sandbox'
if (Test-Path $sandbox) {
  Write-Host '  OK   沙盒已创建' -ForegroundColor Green
  Write-Host ('       位置：' + $sandbox) -ForegroundColor DarkGray
} else {
  Write-Host '  待做 还没建沙盒' -ForegroundColor Yellow
}

Write-Host ''
Write-Host '  =========================' -ForegroundColor Cyan
Write-Host '  你现在在哪一步：' -ForegroundColor Cyan
if (-not ($name -and $mail -and $mail.Contains('@'))) {
  Write-Host '    → 步骤 3：先配 Git 身份' -ForegroundColor Yellow
  Write-Host '      git config --global user.name "你的名字"' -ForegroundColor White
  Write-Host '      git config --global user.email "你的真实邮箱"' -ForegroundColor White
} elseif (-not (Test-Path $sandbox)) {
  Write-Host '    → 步骤 4：建 Git 沙盒' -ForegroundColor Yellow
  Write-Host ('      cd "' + (Join-Path $root '练习区\git-练习') + '"') -ForegroundColor White
  Write-Host '      powershell -ExecutionPolicy Bypass -File 开始练习.ps1' -ForegroundColor White
} else {
  Write-Host '    → 步骤 4：做练习清单 12 题，批改跑到 6/6' -ForegroundColor Yellow
  Write-Host ('      cd "' + (Join-Path $root '练习区\git-练习') + '"') -ForegroundColor White
  Write-Host '      powershell -ExecutionPolicy Bypass -File 检查答案.ps1' -ForegroundColor White
}
Write-Host ''
Write-Host '  提示：上面的命令是绝对路径，直接整行复制就能跑，不用管你在哪个目录。' -ForegroundColor DarkGray
Write-Host ''
