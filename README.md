# Git 文件导出工具

一个用于导出 Git 仓库中指定版本修改文件的 PowerShell 工具，支持图形界面和命令行两种使用方式。

## 功能特点

- ? 支持多个版本号同时处理（commit hash、tag、HEAD~1 等）
- ? 自动去重，避免重复导出相同文件
- ? 保留完整目录结构
- ? 图形界面操作简单直观
- ? 支持中文路径和文件名
- ? 实时显示执行日志和进度

## 文件说明

- `get_changed_files_gui.ps1` - 图形界面版本（推荐使用）
- `get_changed_files.ps1` - 命令行版本

## 使用方法

### 方式一：图形界面（推荐）

1. **运行脚本**
   ```powershell
   .\get_changed_files_gui.ps1
   ```

2. **填写参数**
   - **Git 目录**：选择要处理的 Git 仓库目录（默认为当前目录）
   - **版本号**：输入要导出的版本号，每行一个，支持：
     - Commit Hash：`a1b2c3d4`
     - Tag：`v1.0.0`
     - 相对引用：`HEAD~1`、`HEAD~5`
     - 分支名：`main`、`develop`
   - **导出目录**：选择文件导出的目标目录（默认为 `D:\backup`）

3. **开始导出**
   - 点击"开始导出"按钮
   - 查看执行日志和进度条
   - 完成后会显示成功提示

### 方式二：命令行

使用 `-Versions` 参数指定要处理的版本号：

```powershell
# 处理单个版本
.\get_changed_files.ps1 -Versions "a1b2c3d4"

# 处理多个版本
.\get_changed_files.ps1 -Versions "HEAD~1", "HEAD~2", "v1.0.0"
```

> **注意**：命令行版本的导出目录默认为 `D:\backup`，如需修改请编辑脚本中的 `$targetRoot` 变量。

## 使用示例

### 示例 1：导出最近 3 次提交修改的文件

在图形界面的版本号输入框中输入：
```
HEAD~1
HEAD~2
HEAD~3
```

### 示例 2：导出指定 tag 的文件

```
v1.0.0
v1.0.1
```

### 示例 3：导出指定 commit 的文件

```
a1b2c3d4e5f6
b2c3d4e5f6a7
```

## 工作原理

1. **获取修改文件列表**
   - 使用 `git diff-tree` 命令获取指定版本修改的文件
   - 支持多个版本号同时处理

2. **去重处理**
   - 自动去除重复的文件路径
   - 只导出唯一的文件

3. **复制文件**
   - 保留源文件的完整目录结构（去除盘符）
   - 例如：`D:\phpstudy_pro\WWW\project\file.php` 
   - 导出为：`D:\backup\phpstudy_pro\WWW\project\file.php`

## 系统要求

- Windows 操作系统
- PowerShell 5.1 或更高版本
- Git 已安装并配置到环境变量

## 注意事项

1. **Git 仓库检查**：脚本会自动检查所选目录是否为 Git 仓库
2. **文件存在性**：只会导出当前工作树中存在的文件（已删除的文件会被跳过）
3. **编码支持**：已配置 UTF-8 编码，完整支持中文路径和文件名
4. **权限要求**：确保对 Git 目录有读取权限，对导出目录有写入权限

## 常见问题

### Q: 无法执行 PowerShell 脚本？
A: 可能是执行策略限制，请以管理员身份运行 PowerShell 并执行：
```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Q: 提示"不是 Git 仓库"？
A: 请确保选择的目录包含 `.git` 文件夹，即是一个有效的 Git 仓库。

### Q: 版本号无法识别？
A: 请检查版本号格式是否正确，可以在 Git 仓库中先用 `git log` 查看可用的 commit hash。

### Q: 导出的文件路径很长？
A: 这是为了保留完整的目录结构。如果不需要完整结构，可以修改脚本中的路径处理逻辑。

## 许可证

MIT License

## 作者

本项目创建于 2025 年

