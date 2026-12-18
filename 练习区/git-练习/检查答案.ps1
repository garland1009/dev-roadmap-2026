# Git 练习自动批改
# 用法：powershell -ExecutionPolicy Bypass -File 检查答案.ps1

$ErrorActionPreference = 'Continue'
$sandbox = Join-Path $PSScriptRoot 'sandbox'

if (-not (Test-Path $sandbox)) {
  Write-Host ''
  Write-Host '  沙盒不存在，请先运行 开始练习.ps1' -ForegroundColor Red
  Write-Host ''
  exit 1
}
Set-Location $sandbox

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
Write-Host '  Git 练习批改结果' -ForegroundColor Cyan
Write-Host '  ------------------------------'

$count = (git log --oneline | Measure-Object -Line).Lines
Check-Item 'main 分支上至少 3 次提交（初始沙盒 2 次 + 你自己的提交）' ($count -ge 3) ('当前 ' + $count + ' 次。做完第 5 题就会变成 3 次。')

$tags = (git tag 2>$null) -join ','
Check-Item '已打标签 v1.0' ($tags -like '*v1.0*') '第 9 题：git tag v1.0'

$branches = (git branch --list 2>$null) -join ' '
Check-Item '存在分支 feat/my-branch' ($branches -like '*feat/my-branch*') '第 7 题：git switch -c feat/my-branch'

$status = (git status --porcelain 2>$null) -join ''
Check-Item '工作区干净（没有未提交的改动）' ($status -eq '') '第 4、10、11 题之后应该干净。git status 看看还剩什么。'

$merges = (git log --merges --oneline 2>$null | Measure-Object -Line).Lines
Check-Item '完成过一次分支合并（有 merge 提交）' ($merges -ge 1) '加分题：git merge feat/greeting，把冲突文件里不要的那半删掉再 commit。'

$refs = (git ls-remote --heads origin 2>$null | Measure-Object -Line).Lines
Check-Item '远端 origin 上有 2 个分支（main 和 feat/my-branch）' ($refs -ge 2) ('当前远端 ' + $refs + ' 个分支。第 12 题要用 git push origin --all 把你的分支也推上去。')

Write-Host '  ------------------------------'
if ($pass -eq $total) {
  Write-Host ('  全部通过：' + $pass + '/' + $total + '  Git 这道坎过了，进入阶段 1。') -ForegroundColor Green
} else {
  Write-Host ('  通过 ' + $pass + '/' + $total + '  没过的题看上面的提示重做。') -ForegroundColor Yellow
}
Write-Host ''
