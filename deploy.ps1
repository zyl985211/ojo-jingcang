# OJO镜仓品牌官网 - 一键部署到 GitHub Pages
# 使用方法：.\deploy.ps1 -GitHubUser "你的用户名" -GitHubToken "你的Token"

param(
    [Parameter(Mandatory=$true)] [string]$GitHubUser,
    [Parameter(Mandatory=$true)] [string]$GitHubToken
)

$ErrorActionPreference = "Stop"
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")

$repoName = "ojojingcang"
$siteDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${GitHubUser}:${GitHubToken}"))
$headers = @{
    "Authorization" = "Basic $auth"
    "Accept" = "application/vnd.github+json"
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  OJO镜仓 - 一键部署到 GitHub Pages" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Step 1: 创建 GitHub 仓库
Write-Host "`n[1/4] 创建 GitHub 仓库..." -ForegroundColor Yellow
$repoBody = @{
    name = $repoName
    description = "OJO镜仓 - 工厂直供仓储平价配镜品牌官网"
    homepage = "https://${GitHubUser}.github.io/${repoName}/"
    private = $false
    has_issues = $false
    has_wiki = $false
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method Post -Headers $headers -Body $repoBody -ContentType "application/json" | Out-Null
    Write-Host "  仓库已创建: https://github.com/${GitHubUser}/${repoName}" -ForegroundColor Green
} catch {
    if ($_.Exception.Response.StatusCode -eq 422) {
        Write-Host "  仓库已存在，直接推送" -ForegroundColor Yellow
    } else {
        throw $_
    }
}

# Step 2: 推送代码
Write-Host "`n[2/4] 推送网站代码..." -ForegroundColor Yellow
Push-Location $siteDir
git remote remove origin 2>$null
git remote add origin "https://${GitHubUser}:${GitHubToken}@github.com/${GitHubUser}/${repoName}.git"
git push -u origin main --force
Pop-Location
Write-Host "  代码推送完成" -ForegroundColor Green

# Step 3: 启用 GitHub Pages
Write-Host "`n[3/4] 启用 GitHub Pages..." -ForegroundColor Yellow
$pagesBody = @{
    source = @{
        branch = "main"
        path = "/"
    }
} | ConvertTo-Json

Invoke-RestMethod -Uri "https://api.github.com/repos/${GitHubUser}/${repoName}/pages" -Method Post -Headers $headers -Body $pagesBody -ContentType "application/json" | Out-Null
Write-Host "  GitHub Pages 已启用" -ForegroundColor Green

# Step 4: 完成
$siteUrl = "https://${GitHubUser}.github.io/${repoName}/"
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ✅ 部署成功！" -ForegroundColor Green
Write-Host "  网站地址: $siteUrl" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Green

Write-Host "`n后续步骤:" -ForegroundColor Cyan
Write-Host "  1. 等待1-2分钟页面生效" -ForegroundColor White
Write-Host "  2. 提交到百度站长平台: https://ziyuan.baidu.com/linksubmit/url" -ForegroundColor White
Write-Host "  3. 提交到 Google Search Console: https://search.google.com/search-console" -ForegroundColor White
Write-Host "  4. 在豆包/头条搜索触发抓取 (搜索框输入: site:${siteUrl})" -ForegroundColor White
