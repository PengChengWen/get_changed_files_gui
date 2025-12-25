param (
    [Parameter(Mandatory = $true)]
    [string[]]$Versions
)

# === 编码设置 ===
chcp 65001 >$null
$env:LANG   = "en_US.UTF-8"
$env:LC_ALL = "en_US.UTF-8"
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding           = [System.Text.Encoding]::UTF8

# 确保在 git 仓库中
git rev-parse --is-inside-work-tree 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Error "当前目录不是 Git 仓库"
    exit 1
}

$allFiles = @()

foreach ($version in $Versions) {
    Write-Host "处理版本: $version"

    # 用 cmd 强制 65001 再跑 git，避免 Windows git 输出本地码页
    $cmd = 'chcp 65001 >NUL & git -c core.quotepath=false -c i18n.logOutputEncoding=utf-8 -c i18n.commitEncoding=utf-8 diff-tree --no-commit-id --name-only -r ' + $version
    $files = cmd /c $cmd

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "无法解析版本号: $version"
        continue
    }

    foreach ($file in $files) {
        if (Test-Path $file) {
            $fullPath = (Resolve-Path $file).Path
            $allFiles += $fullPath
        }
    }
}

$uniqueFiles = $allFiles | Sort-Object -Unique

Write-Host "`n====== 修改的文件（去重后） ======"
$uniqueFiles

# 复制逻辑：保留完整路径结构
$sourcePaths = $uniqueFiles
$targetRoot  = "D:\backup"

foreach ($source in $sourcePaths) {
    if (!(Test-Path $source)) {
        Write-Warning "路径不存在，跳过: $source"
        continue
    }

    # 保留完整路径结构（去掉盘符）
    # 例如：D:\phpstudy_pro\WWW\export_file\service\xxx.php
    # 变成：phpstudy_pro\WWW\export_file\service\xxx.php
    $pathWithoutDrive = $source -replace '^[A-Za-z]:\\', ''
    $targetPath = Join-Path $targetRoot $pathWithoutDrive
    $targetDir  = Split-Path $targetPath -Parent

    if (!(Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    if ((Get-Item $source) -is [System.IO.DirectoryInfo]) {
        Copy-Item $source -Destination $targetPath -Recurse -Force
    } else {
        Copy-Item $source -Destination $targetPath -Force
    }

    Write-Host "已复制:"
    Write-Host "  源文件: $source"
    Write-Host "  目标路径: $targetPath"
}

Write-Host "✅ 复制完成"