Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# 设置编码
chcp 65001 >$null
$env:LANG   = "en_US.UTF-8"
$env:LC_ALL = "en_US.UTF-8"
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding           = [System.Text.Encoding]::UTF8

# 创建主窗口
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Git 文件导出工具'
$form.Size = New-Object System.Drawing.Size(700, 600)
$form.StartPosition = 'CenterScreen'
$form.Font = New-Object System.Drawing.Font("Microsoft YaHei UI", 9)

# Git 目录选择
$labelGitDir = New-Object System.Windows.Forms.Label
$labelGitDir.Location = New-Object System.Drawing.Point(10, 20)
$labelGitDir.Size = New-Object System.Drawing.Size(100, 20)
$labelGitDir.Text = 'Git 目录:'
$form.Controls.Add($labelGitDir)

$textBoxGitDir = New-Object System.Windows.Forms.TextBox
$textBoxGitDir.Location = New-Object System.Drawing.Point(120, 18)
$textBoxGitDir.Size = New-Object System.Drawing.Size(450, 23)
$textBoxGitDir.Text = (Get-Location).Path
$form.Controls.Add($textBoxGitDir)

$btnBrowseGit = New-Object System.Windows.Forms.Button
$btnBrowseGit.Location = New-Object System.Drawing.Point(580, 17)
$btnBrowseGit.Size = New-Object System.Drawing.Size(90, 25)
$btnBrowseGit.Text = '浏览...'
$btnBrowseGit.Add_Click({
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = "选择 Git 仓库目录"
    $folderBrowser.SelectedPath = $textBoxGitDir.Text
    if ($folderBrowser.ShowDialog() -eq 'OK') {
        $textBoxGitDir.Text = $folderBrowser.SelectedPath
    }
})
$form.Controls.Add($btnBrowseGit)

# 版本号输入
$labelVersions = New-Object System.Windows.Forms.Label
$labelVersions.Location = New-Object System.Drawing.Point(10, 60)
$labelVersions.Size = New-Object System.Drawing.Size(660, 20)
$labelVersions.Text = '版本号 (每行一个，支持 commit hash、tag、HEAD~1 等):'
$form.Controls.Add($labelVersions)

$textBoxVersions = New-Object System.Windows.Forms.TextBox
$textBoxVersions.Location = New-Object System.Drawing.Point(10, 85)
$textBoxVersions.Size = New-Object System.Drawing.Size(660, 80)
$textBoxVersions.Multiline = $true
$textBoxVersions.ScrollBars = 'Vertical'
$textBoxVersions.Text = ""
$form.Controls.Add($textBoxVersions)

# 导出目录选择
$labelExportDir = New-Object System.Windows.Forms.Label
$labelExportDir.Location = New-Object System.Drawing.Point(10, 180)
$labelExportDir.Size = New-Object System.Drawing.Size(100, 20)
$labelExportDir.Text = '导出目录:'
$form.Controls.Add($labelExportDir)

$textBoxExportDir = New-Object System.Windows.Forms.TextBox
$textBoxExportDir.Location = New-Object System.Drawing.Point(120, 178)
$textBoxExportDir.Size = New-Object System.Drawing.Size(450, 23)
$textBoxExportDir.Text = "D:\backup"
$form.Controls.Add($textBoxExportDir)

$btnBrowseExport = New-Object System.Windows.Forms.Button
$btnBrowseExport.Location = New-Object System.Drawing.Point(580, 177)
$btnBrowseExport.Size = New-Object System.Drawing.Size(90, 25)
$btnBrowseExport.Text = '浏览...'
$btnBrowseExport.Add_Click({
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = "选择导出目标目录"
    $folderBrowser.SelectedPath = $textBoxExportDir.Text
    if ($folderBrowser.ShowDialog() -eq 'OK') {
        $textBoxExportDir.Text = $folderBrowser.SelectedPath
    }
})
$form.Controls.Add($btnBrowseExport)

# 进度条
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(10, 215)
$progressBar.Size = New-Object System.Drawing.Size(660, 23)
$progressBar.Style = 'Continuous'
$form.Controls.Add($progressBar)

# 执行按钮
$btnExecute = New-Object System.Windows.Forms.Button
$btnExecute.Location = New-Object System.Drawing.Point(290, 250)
$btnExecute.Size = New-Object System.Drawing.Size(120, 35)
$btnExecute.Text = '开始导出'
$btnExecute.Font = New-Object System.Drawing.Font("Microsoft YaHei UI", 10, [System.Drawing.FontStyle]::Bold)
$btnExecute.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$btnExecute.ForeColor = [System.Drawing.Color]::White
$btnExecute.FlatStyle = 'Flat'
$form.Controls.Add($btnExecute)

# 输出日志
$labelLog = New-Object System.Windows.Forms.Label
$labelLog.Location = New-Object System.Drawing.Point(10, 300)
$labelLog.Size = New-Object System.Drawing.Size(100, 20)
$labelLog.Text = '执行日志:'
$form.Controls.Add($labelLog)

$textBoxLog = New-Object System.Windows.Forms.TextBox
$textBoxLog.Location = New-Object System.Drawing.Point(10, 325)
$textBoxLog.Size = New-Object System.Drawing.Size(660, 210)
$textBoxLog.Multiline = $true
$textBoxLog.ScrollBars = 'Vertical'
$textBoxLog.ReadOnly = $true
$textBoxLog.BackColor = [System.Drawing.Color]::Black
$textBoxLog.ForeColor = [System.Drawing.Color]::LightGreen
$textBoxLog.Font = New-Object System.Drawing.Font("Consolas", 9)
$form.Controls.Add($textBoxLog)

# 日志输出函数
function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $textBoxLog.AppendText("[$timestamp] $message`r`n")
    $textBoxLog.SelectionStart = $textBoxLog.Text.Length
    $textBoxLog.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

# 执行按钮点击事件
$btnExecute.Add_Click({
    try {
        $btnExecute.Enabled = $false
        $textBoxLog.Clear()
        $progressBar.Value = 0
        
        # 验证输入
        $gitDir = $textBoxGitDir.Text.Trim()
        $exportDir = $textBoxExportDir.Text.Trim()
        $versionText = $textBoxVersions.Text.Trim()
        
        if ([string]::IsNullOrWhiteSpace($gitDir)) {
            [System.Windows.Forms.MessageBox]::Show("请选择 Git 目录！", "错误", 'OK', 'Error')
            return
        }
        
        if ([string]::IsNullOrWhiteSpace($versionText)) {
            [System.Windows.Forms.MessageBox]::Show("请输入至少一个版本号！", "错误", 'OK', 'Error')
            return
        }
        
        if ([string]::IsNullOrWhiteSpace($exportDir)) {
            [System.Windows.Forms.MessageBox]::Show("请选择导出目录！", "错误", 'OK', 'Error')
            return
        }
        
        # 切换到 Git 目录
        Push-Location $gitDir
        
        Write-Log "检查 Git 仓库..."
        git rev-parse --is-inside-work-tree 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            [System.Windows.Forms.MessageBox]::Show("所选目录不是 Git 仓库！", "错误", 'OK', 'Error')
            Pop-Location
            return
        }
        
        # 解析版本号
        $versions = $versionText -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
        Write-Log "共 $($versions.Count) 个版本待处理"
        
        $allFiles = @()
        $progressStep = 50 / $versions.Count
        
        foreach ($version in $versions) {
            Write-Log "处理版本: $version"
            
            # 获取该版本修改的文件
            $cmd = 'chcp 65001 >NUL & git -c core.quotepath=false -c i18n.logOutputEncoding=utf-8 -c i18n.commitEncoding=utf-8 diff-tree --no-commit-id --name-only -r ' + $version
            $files = cmd /c $cmd
            
            if ($LASTEXITCODE -ne 0) {
                Write-Log "  ? 警告: 无法解析版本号 $version"
                continue
            }
            
            $fileCount = 0
            foreach ($file in $files) {
                if (Test-Path $file) {
                    $fullPath = (Resolve-Path $file).Path
                    $allFiles += $fullPath
                    $fileCount++
                }
            }
            
            Write-Log "  找到 $fileCount 个文件"
            $progressBar.Value = [Math]::Min(50, $progressBar.Value + $progressStep)
        }
        
        Pop-Location
        
        # 去重
        $uniqueFiles = $allFiles | Sort-Object -Unique
        Write-Log "`n====== 共找到 $($uniqueFiles.Count) 个不重复的文件 ======"
        foreach ($file in $uniqueFiles) {
            Write-Log "  - $file"
        }
        Write-Log ""
        
        if ($uniqueFiles.Count -eq 0) {
            Write-Log "没有找到需要导出的文件"
            [System.Windows.Forms.MessageBox]::Show("没有找到需要导出的文件！", "提示", 'OK', 'Information')
            return
        }
        
        # 复制文件
        Write-Log "====== 开始复制文件 ======"
        
        $targetRoot = $exportDir
        $copyProgressStep = 50 / $uniqueFiles.Count
        $copiedCount = 0
        $copiedFiles = @()
        
        foreach ($source in $uniqueFiles) {
            if (!(Test-Path $source)) {
                Write-Log "? 跳过不存在的路径: $source"
                continue
            }
            
            # 保留完整路径结构（去掉盘符）
            # 例如：D:\phpstudy_pro\WWW\export_file\service\xxx.php
            # 变成：phpstudy_pro\WWW\export_file\service\xxx.php
            $pathWithoutDrive = $source -replace '^[A-Za-z]:\\', ''
            $targetPath = Join-Path $targetRoot $pathWithoutDrive
            $targetDir = Split-Path $targetPath -Parent
            $relativePath = $source
            
            # 创建目标目录
            if (!(Test-Path $targetDir)) {
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            
            # 复制文件或目录
            if ((Get-Item $source) -is [System.IO.DirectoryInfo]) {
                Copy-Item $source -Destination $targetPath -Recurse -Force
            } else {
                Copy-Item $source -Destination $targetPath -Force
            }
            
            $copiedCount++
            $copiedFiles += $targetPath
            Write-Log "[$copiedCount/$($uniqueFiles.Count)] ? 已复制"
            Write-Log "  源文件: $source"
            Write-Log "  目标路径: $targetPath"
            Write-Log ""
            $progressBar.Value = [Math]::Min(100, $progressBar.Value + $copyProgressStep)
        }
        
        $progressBar.Value = 100
        Write-Log "====== ? 导出完成 ======"
        Write-Log "共导出 $copiedCount 个文件"
        Write-Log "导出目录: $exportDir"
        Write-Log ""
        Write-Log "已导出文件完整路径列表："
        foreach ($file in $copiedFiles) {
            Write-Log "  - $file"
        }
        [System.Windows.Forms.MessageBox]::Show("成功导出 $copiedCount 个文件到：`n$exportDir", "完成", 'OK', 'Information')
        
    } catch {
        Write-Log "? 错误: $_"
        [System.Windows.Forms.MessageBox]::Show("执行出错：$_", "错误", 'OK', 'Error')
    } finally {
        $btnExecute.Enabled = $true
        Pop-Location -ErrorAction SilentlyContinue
    }
})

# 显示窗口
$form.Add_Shown({$form.Activate()})
[void]$form.ShowDialog()

