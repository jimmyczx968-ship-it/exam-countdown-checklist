# 备考倒计时清单 · 一键部署到 GitHub Pages
# 用法（在你自己的电脑上，PowerShell 里运行）：
#   .\deploy-to-github-pages.ps1
# 需要：已安装 git，并且已登录 GitHub（gh auth login）
# 作用：创建公开仓库 -> 推送站点文件 -> 开启 Pages -> 输出访问网址

$ErrorActionPreference = 'Stop'

$repoName = Read-Host "仓库名（回车默认 exam-countdown-checklist）"
if ([string]::IsNullOrWhiteSpace($repoName)) { $repoName = 'exam-countdown-checklist' }

$siteDir = Join-Path $PSScriptRoot '.'
if (-not (Test-Path (Join-Path $siteDir 'index.html'))) {
  Write-Host "找不到 index.html，请在 task-checklist 目录下运行本脚本。" -ForegroundColor Red
  exit 1
}

# 1) 检查登录
$ghCheck = & gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "你还没有登录 GitHub，请先运行： gh auth login" -ForegroundColor Yellow
  exit 1
}
$owner = (& gh api user --jq .login) | Select-Object -First 1
if ([string]::IsNullOrWhiteSpace($owner)) { Write-Host "无法获取 GitHub 用户名"; exit 1 }
Write-Host "已登录 GitHub 账号：$owner" -ForegroundColor Green

# 2) 建仓库
& gh repo create $repoName --public --description "备考倒计时清单 PWA"
if ($LASTEXITCODE -ne 0) {
  Write-Host "建仓库失败，可能仓库已存在。继续尝试复用已有仓库…" -ForegroundColor Yellow
}

# 3) 推送站点文件
$work = Join-Path $env:TEMP ("ghpages-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null

Copy-Item (Join-Path $siteDir 'index.html') $work -Force
Copy-Item (Join-Path $siteDir 'manifest.json') $work -Force
Copy-Item (Join-Path $siteDir 'sw.js') $work -Force
Copy-Item (Join-Path $siteDir '.nojekyll') $work -Force -ErrorAction SilentlyContinue
if (Test-Path (Join-Path $siteDir 'icons')) { Copy-Item (Join-Path $siteDir 'icons') $work -Recurse -Force }

Push-Location $work
& git init -q
& git add -A
& git commit -q -m "deploy: 备考倒计时清单 PWA"
& git branch -M main
& git remote add origin "https://github.com/$owner/$repoName.git"
& git push -u -f origin main
Pop-Location

Remove-Item $work -Recurse -Force

# 4) 开启 GitHub Pages
& gh api -X POST "repos/$owner/$repoName/pages" `
  -F "source[branch]=main" -F "source[path]=/" 2>&1 | Out-Null

# 5) 输出网址
$url = "https://$owner.github.io/$repoName/"
Write-Host ""
Write-Host "部署完成！1-3 分钟后访问：" -ForegroundColor Green
Write-Host $url -ForegroundColor Cyan
Write-Host "把这个网址发回群里，由测试做上线复测。"
