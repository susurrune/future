# 未来 · FUTURE — 一键部署到 GitHub
param(
    [string]$Token = $env:GITHUB_TOKEN,
    [string]$RepoName = "future",
    [string]$Description = "成为更有内核、更有能力的人 · 一个关于未来的项目",
    [string]$CommitMessage = "init: 未来项目初版"
)

$ErrorActionPreference = "Stop"

Write-Host "⟁ 正在部署「未来」项目到 GitHub..." -ForegroundColor Cyan

# 1. 获取用户名
Write-Host "[1/5] 获取 GitHub 用户信息..." -ForegroundColor Yellow
$user = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers @{
    Authorization = "token $Token"
}
$username = $user.login
Write-Host "   → 用户: $username" -ForegroundColor Green

# 2. 检查仓库是否已存在
Write-Host "[2/5] 检查仓库是否已存在..." -ForegroundColor Yellow
try {
    $existing = Invoke-RestMethod -Uri "https://api.github.com/repos/$username/$RepoName" -Headers @{
        Authorization = "token $Token"
    } -ErrorAction Stop
    Write-Host "   → 仓库已存在，使用现有仓库" -ForegroundColor Yellow
} catch {
    # 仓库不存在，创建新仓库
    Write-Host "   → 仓库不存在，正在创建..." -ForegroundColor Yellow
    $body = @{
        name = $RepoName
        description = $Description
        auto_init = $false
        private = $false
    } | ConvertTo-Json

    Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" `
        -Headers @{ Authorization = "token $Token"; "Content-Type" = "application/json" } `
        -Body $body | Out-Null
    Write-Host "   → 仓库创建成功" -ForegroundColor Green
}

# 3. 进入项目目录，初始化 git
Write-Host "[3/5] 初始化 Git 仓库..." -ForegroundColor Yellow
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

if (Test-Path ".git") {
    Write-Host "   → Git 仓库已存在" -ForegroundColor Yellow
} else {
    git init
    Write-Host "   → Git 仓库初始化完成" -ForegroundColor Green
}

# 4. 添加并提交文件
Write-Host "[4/5] 添加并提交文件..." -ForegroundColor Yellow
git add -A
git commit --allow-empty -m $CommitMessage

# 5. 推送到远程
Write-Host "[5/5] 推送到 GitHub..." -ForegroundColor Yellow
$remoteUrl = "https://$username`:$Token@github.com/$username/$RepoName.git"

# 检查远程是否已存在
$remoteExists = git remote | Select-String "origin"
if (-not $remoteExists) {
    git remote add origin $remoteUrl
} else {
    git remote set-url origin $remoteUrl
}

git branch -M main
git push -u origin main --force

Write-Host ""
Write-Host "✓ 部署完成!" -ForegroundColor Green
Write-Host "   → 仓库: https://github.com/$username/$RepoName" -ForegroundColor Cyan
Write-Host "   → 页面: https://$username.github.io/$RepoName/" -ForegroundColor Cyan

# 清理：移除远程 URL 中的 token 痕迹
git remote set-url origin "https://github.com/$username/$RepoName.git"

Read-Host "按 Enter 键退出"
