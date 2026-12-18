# 把学习仓库复制到你自己的电脑目录（强烈建议做一次）
# 用法：powershell -ExecutionPolicy Bypass -File 迁移到我的电脑.ps1

$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$target = 'C:\Users\86151\projects\dev-roadmap-2026'

Write-Host ''
Write-Host ('  源目录：' + $src) -ForegroundColor DarkGray
Write-Host ('  目标目录：' + $target) -ForegroundColor Cyan
Write-Host ''

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
robocopy $src $target /E /XD (Join-Path $target '练习区\git-练习\sandbox') /NFL /NDL /NP | Out-Null
if ($LASTEXITCODE -ge 8) {
  Write-Host '  复制失败，把上面的报错发给我' -ForegroundColor Red
  exit 1
}

Write-Host '  已复制完成（含 .git 历史）' -ForegroundColor Green
Write-Host ''
Write-Host '  现在做两件事：' -ForegroundColor White
Write-Host '   1. 用 VS Code 打开这个目录：' -ForegroundColor White
Write-Host ('      ' + $target) -ForegroundColor Cyan
Write-Host '   2. 之后所有学习都在这个目录里做' -ForegroundColor White
Write-Host ''
Write-Host '  要我帮你用 VS Code 打开吗？执行：' -ForegroundColor DarkGray
Write-Host ('      code "' + $target + '"') -ForegroundColor DarkGray
Write-Host ''
