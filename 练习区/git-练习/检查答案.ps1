# Git 练习自动批改
# 用法：powershell -ExecutionPolicy Bypass -File 检查答案.ps1

$ErrorActionPreference = 'Continue'
$root = Join-Path $PSScriptRoot 'sandbox'

if (-not (Test-Path $root)) {
  Write-Host '沙盒不存在，请先运行 开始练习.ps1' -ForegroundColor Red
  exit 1
}
Set-Location $root

$script:pass = 0
$total = 6

function Check-Item {
  param([string]$name, [bool]$ok, [string]$hint)
  if ($ok) {
    Write-Host ('  [PASS] ' + $name) -ForegroundColor Green
    $script:pass += 1
  } else {
    Write-Host ('  [FAIL] ' + $name) -ForegroundColor Yellow
    Write-Host ('         提示：' + $hint) -ForegroundColor DarkGray
  }
}

Write-Host ''
Write-Host 'Git 练习批改结果' -ForegroundColor Cyan
Write-Host ('------------------------------')

$commitCount = (git log --oneline 2>$null | Measure-Object -Line).Lines
Check-Item '至少 4 次提交（初始 + 你的 3 次以上）' ($commitCount -ge 4) ('当前 ' + $commitCount + ' 次。完成第 5、7 题会新增提交。')

$tags = (git tag 2>$null) -join ','
Check-Item '已打标签 v1.0' ($tags -like '*v1.0*') '完成第 9 题：git tag v1.0'

$branches = (git branch --list 2>$null) -join ' '
Check-Item '存在分支 feat/my-branch' ($branches -like '*feat/my-branch*') '完成第 7 题：git switch -c feat/my-branch'

$status = (git status --porcelain 2>$null) -join ''
Check-Item '工作区干净（没有未提交的改动）' ($status -eq '') '完成第 4、10、11 题后应该干净。'

$merges = (git log --merges --oneline 2>$null | Measure-Object -Line).Lines
Check-Item '完成过一次分支合并（有 merge 提交）' ($merges -ge 1) '完成加分题：git merge feat/greeting 并解决冲突。'

$remote = (git ls-remote origin 2>$null | Measure-Object -Line).Lines
Check-Item '已推送到远端 origin' ($remote -ge 1) '完成第 12 题：git push origin main'

Write-Host ('------------------------------')
if ($pass -eq $total) {
  Write-Host ('全部通过：' + $pass + '/' + $total + '  Git 这道坎过了，进入阶段 1。') -ForegroundColor Green
} else {
  Write-Host ('通过 ' + $pass + '/' + $total + '  未通过的题看上面的提示重做。') -ForegroundColor Yellow
}
Write-Host ''
