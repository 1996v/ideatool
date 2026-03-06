# JetBrains激活脚本 - 由 idek.pro 提供
# 淘宝店铺：猿码星球
# 需要授权码验证后才能激活

# 全局错误处理
function Global-ErrorHandler {
    param([string]$ErrorMessage)
    
    Write-Host ""
    Write-Host "══════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Log "发生错误: $ErrorMessage" "Red" "💥"
    Write-Log "可能是安全软件阻止了脚本执行" "Yellow" "🛡️"
    Write-Log "建议操作:" "Cyan" "💡"
    Write-Log "1. 暂时关闭安全软件" "White" "   1️⃣"
    Write-Log "2. 重新以管理员身份运行此脚本" "White" "   2️⃣"
    Write-Log "3. 如果问题持续，请联系客服" "White" "   3️⃣"
    Write-Host ""
    Write-Host "按任意键退出..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# 编码设置
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# TLS/SSL安全设置 - 解决连接问题
try {
    # 启用所有TLS版本以兼容不同系统
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls11 -bor [Net.SecurityProtocolType]::Tls
    Write-Host "TLS安全协议已配置" -ForegroundColor Green
} catch {
    Write-Host "TLS配置失败，但继续执行..." -ForegroundColor Yellow
}

# 忽略SSL证书验证（用于解决证书问题）
try {
    Add-Type -TypeDefinition @"
        using System.Net;
        using System.Security.Cryptography.X509Certificates;
        public class TrustAllCertsPolicy : ICertificatePolicy {
            public bool CheckValidationResult(
                ServicePoint srvPoint, X509Certificate certificate,
                WebRequest request, int certificateProblem) {
                return true;
            }
        }
"@ -ErrorAction SilentlyContinue
    [System.Net.ServicePointManager]::CertificatePolicy = New-Object TrustAllCertsPolicy
    Write-Host "SSL证书验证已放宽" -ForegroundColor Green
} catch {
    Write-Host "SSL证书配置失败，但继续执行..." -ForegroundColor Yellow
}

# 全局配置 - 离线版本
$script:script_root = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:files_dir = Join-Path $script:script_root "files"

# 工作目录设置
$script:work_dir = "C:\Users\Public\idecode"
$script:config_dir = "$script:work_dir\config"
$script:plugins_dir = "$script:work_dir\plugins"
$script:keys_dir = "$script:work_dir\keys"

# JetBrains 产品列表
$script:jetbrainsProducts = @(
    @{ name = "idea";     displayName = "IntelliJ IDEA";     processes = @("idea", "idea64"); envVar = "IDEA_VM_OPTIONS" },
    @{ name = "clion";    displayName = "CLion";             processes = @("clion", "clion64"); envVar = "CLION_VM_OPTIONS" },
    @{ name = "phpstorm"; displayName = "PhpStorm";          processes = @("phpstorm", "phpstorm64"); envVar = "PHPSTORM_VM_OPTIONS" },
    @{ name = "goland";   displayName = "GoLand";            processes = @("goland", "goland64"); envVar = "GOLAND_VM_OPTIONS" },
    @{ name = "pycharm";  displayName = "PyCharm";           processes = @("pycharm", "pycharm64"); envVar = "PYCHARM_VM_OPTIONS" },
    @{ name = "webstorm"; displayName = "WebStorm";          processes = @("webstorm", "webstorm64"); envVar = "WEBSTORM_VM_OPTIONS" },
    @{ name = "rider";    displayName = "Rider";             processes = @("rider", "rider64"); envVar = "RIDER_VM_OPTIONS" },
    @{ name = "datagrip"; displayName = "DataGrip";          processes = @("datagrip", "datagrip64"); envVar = "DATAGRIP_VM_OPTIONS" },
    @{ name = "rubymine"; displayName = "RubyMine";          processes = @("rubymine", "rubymine64"); envVar = "RUBYMINE_VM_OPTIONS" },
    @{ name = "appcode";  displayName = "AppCode";           processes = @("appcode"); envVar = "APPCODE_VM_OPTIONS" },
    @{ name = "dataspell"; displayName = "DataSpell";        processes = @("dataspell"); envVar = "DATASPELL_VM_OPTIONS" },
    @{ name = "rustrover"; displayName = "RustRover";        processes = @("rustrover"); envVar = "RUSTROVER_VM_OPTIONS" }
)

# 全局变量存储剩余使用次数
$script:remainingUses = 0

# 日志函数 - 美化版本
function Write-Log {
    param(
        [string]$message,
        [string]$color = "White",
        [string]$emoji = ""
    )
    $timestamp = Get-Date -Format "HH:mm:ss"
    $emojiText = if ($emoji) { "$emoji " } else { "" }
    Write-Host "[$timestamp] $emojiText$message" -ForegroundColor $color
}

# 美化进度条
function Write-ProgressBar {
    param(
        [int]$percent,
        [string]$status = "处理中...",
        [string]$emoji = "🔄"
    )
    $barLength = 25
    $filledBars = [math]::Floor($percent / (100 / $barLength))
    $emptyBars = $barLength - $filledBars
    $progressBar = "$emoji [" + ("█" * $filledBars) + ("░" * $emptyBars) + "]"
    Write-Host "`r$progressBar $percent% - $status" -NoNewline -ForegroundColor Cyan
}

# 显示标题
function Show-Header {
    Clear-Host
    Write-Host ""
    Write-Host "🚀 JetBrains 专业激活系统" -ForegroundColor Magenta
    Write-Host "══════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Host "淘宝店铺：猿码星球 | 专业正版激活解决方案" -ForegroundColor Yellow
    Write-Host ""
}

# 授权码验证函数
function Verify-ActivationCode {
    Show-Header
    Write-Log "特别说明：如果您是刚安装的软件，请至少打开一次软件后再进行激活！" "Red" "🔐"
    Write-Log "需要授权码验证后才能继续" "Yellow" "🔐"
    Write-Log "打开网站获取授权码：http://idecode.top/" "Green" "🛒"
    
    $maxAttempts = 3
    $attempts = 0
    
    while ($attempts -lt $maxAttempts) {
        $attempts++
        
        # 获取用户输入的授权码
        Write-Host ""
        $activationCode = Read-Host "   🔑 请输入授权码 (尝试 $attempts/$maxAttempts)"
        
        if ([string]::IsNullOrWhiteSpace($activationCode)) {
            Write-Log "授权码不能为空，请重新输入" "Red" "❌"
            continue
        }
        
        # 验证授权码格式（16位十六进制）
        if ($activationCode -notmatch "^[a-fA-F0-9]{16}$") {
            Write-Log "授权码格式错误，应为16位数字和字母组合" "Red" "❌"
            continue
        }
        
        Write-Log "正在验证授权码..." "Yellow" "🔍"
        
        try {
            # 构建验证请求
            $verifyBody = @{
                code = $activationCode
            } | ConvertTo-Json
            
            # 发送验证请求到指定后台地址
            $verifyResponse = Invoke-RestMethod -Uri $script:url_verify -Method POST -Body $verifyBody -ContentType "application/json" -TimeoutSec 30
            
            if ($verifyResponse.success) {
                # 保存剩余使用次数到全局变量
                $script:remainingUses = $verifyResponse.remaining_uses
                Write-Log "授权码验证成功！" "Green" "✅"
                Write-Log "剩余使用次数: $($verifyResponse.remaining_uses)" "Cyan" "📊"
                Write-Log "开始激活流程..." "Green" "⚡"
                Start-Sleep -Seconds 2
                return $true
            } else {
                # 根据错误码显示不同的错误信息
                $errorCode = $verifyResponse.error_code
                switch ($errorCode) {
                    300 { 
                        Write-Log "激活码无效，请检查后重新输入" "Red" "❌"
                    }
                    301 { 
                        Write-Log "激活码已被禁用，无法使用" "Red" "🚫"
                        return $false
                    }
                    302 { 
                        Write-Log "激活码使用次数已满" "Red" "🔚"
                        return $false
                    }
                    default {
                        Write-Log "授权码验证失败: $($verifyResponse.message)" "Red" "❌"
                    }
                }
                
                # 如果是300错误（激活码无效），继续尝试；如果是301或302错误，直接退出
                if ($errorCode -eq 301 -or $errorCode -eq 302) {
                    if ($attempts -eq $maxAttempts) {
                        Write-Log "已达到最大尝试次数，脚本退出" "Red" "🚫"
                        return $false
                    }
                } else {
                    if ($attempts -eq $maxAttempts) {
                        Write-Log "已达到最大尝试次数，脚本退出" "Red" "🚫"
                        return $false
                    }
                }
            }
            
        } catch {
            # 当服务器返回400错误时，尝试从异常中提取错误信息
            if ($_.Exception.Response -ne $null) {
                $statusCode = $_.Exception.Response.StatusCode.value__
                if ($statusCode -eq 400) {
                    # 读取错误响应流
                    $stream = $_.Exception.Response.GetResponseStream()
                    $stream.Position = 0
                    $reader = New-Object System.IO.StreamReader($stream)
                    $responseBody = $reader.ReadToEnd()
                    $reader.Close()
                    $stream.Close()
                    
                    # 解析JSON响应
                    try {
                        $errorResponse = $responseBody | ConvertFrom-Json
                        $errorCode = $errorResponse.error_code
                        $errorMessage = $errorResponse.message
                        
                        # 根据错误码显示不同的错误信息
                        switch ($errorCode) {
                            300 { 
                                Write-Log "激活码无效，请检查后重新输入" "Red" "❌"
                            }
                            301 { 
                                Write-Log "激活码已被禁用，无法使用" "Red" "🚫"
                                return $false
                            }
                            302 { 
                                Write-Log "激活码使用次数已满" "Red" "🔚"
                                return $false
                            }
                            default {
                                Write-Log "授权码验证失败: $errorMessage" "Red" "❌"
                            }
                        }
                    } catch {
                        Write-Log "无法解析服务器响应: $($_.Exception.Message)" "Red" "❌"
                    }
                } else {
                    Write-Log "验证请求失败，HTTP状态码: $statusCode" "Red" "❌"
                }
            } else {
                Write-Log "验证请求失败: $($_.Exception.Message)" "Red" "❌"
            }
            
            if ($attempts -eq $maxAttempts) {
                Write-Log "网络连接失败，请检查网络后重试" "Red" "🌐"
                return $false
            }
        }
    }
    
    return $false
}

# 检查360杀毒软件干扰
function Check-Antivirus-Interference {
    Write-Log "检查系统环境..." "Cyan" "🛡️"
    
    # 只检查360安全卫士相关进程
    $antivirusProcesses = @(
        "360sd",      # 360杀毒
        "360tray"     # 360安全卫士
    )
    
    $runningAV = @()
    
    foreach ($avProc in $antivirusProcesses) {
        $processes = Get-Process -Name "*$avProc*" -ErrorAction SilentlyContinue
        if ($processes) {
            foreach ($proc in $processes) {
                $runningAV += $avProc
                Write-Log "检测到360安全软件: $avProc (PID: $($proc.Id))" "Yellow" "⚠️"
            }
        }
    }
    
    if ($runningAV.Count -gt 0) {
        Write-Log "发现360安全软件可能会干扰激活过程！" "Red" "🛡️"
        Write-Log "建议暂时退出360安全软件后再继续激活！" "Yellow" "💡"
        Write-Log "郑重声明：激活没有任何安全风险！只起到激活作用，放心使用！只是360可能会导致激活失败！" "Yellow" "💡"
        Write-Log "退出方法：右键点击360托盘图标 -> 退出" "White" "   "
        
        $choice = Read-Host "先退出360再继续激活，是否继续激活？(Y-继续/N-退出)"
        if ($choice -notmatch "^[Yy]") {
            Write-Log "用户选择退出" "Yellow" "👋"
            return $false
        }
    } else {
        Write-Log "未发现360安全软件运行" "Green" "✅"
    }
    
    Write-Log "系统环境检查完成" "Green" "✅"
    return $true
}

# 检查是否有JetBrains软件正在运行（仅通过进程检测）
function Check-RunningProcesses {
    Show-Header
    Write-Log "检查JetBrains软件运行状态..." "Cyan" "🔍"
    
    $runningProcesses = @()
    
    # 获取所有进程
    $allProcesses = Get-Process -ErrorAction SilentlyContinue
    
    foreach ($process in $allProcesses) {
        $processName = $process.ProcessName.ToLower()
        $isJetBrainsProcess = $false
        $detectedProduct = ""
        
        # 检查每个JetBrains产品的进程名
        foreach ($product in $script:jetbrainsProducts) {
            foreach ($procName in $product.processes) {
                if ($processName -eq $procName.ToLower() -or $processName.StartsWith($procName.ToLower())) {
                    $isJetBrainsProcess = $true
                    $detectedProduct = $product.displayName
                    break
                }
            }
            if ($isJetBrainsProcess) { break }
        }
        
        # 如果进程名匹配，进一步验证
        if ($isJetBrainsProcess) {
            try {
                # 检查进程路径是否包含JetBrains
                $processPath = $process.Path
                if ($processPath -and $processPath -match "JetBrains") {
                    $runningProcesses += @{
                        Process = $process
                        Product = $detectedProduct
                        Name = $process.ProcessName
                        Id = $process.Id
                        Path = $processPath
                    }
                } else {
                    # 即使路径不包含JetBrains，但进程名精确匹配，也认为是JetBrains进程
                    $runningProcesses += @{
                        Process = $process
                        Product = $detectedProduct
                        Name = $process.ProcessName
                        Id = $process.Id
                        Path = $processPath
                    }
                }
            } catch {
                # 如果无法获取路径，但进程名匹配，也认为是JetBrains进程
                $runningProcesses += @{
                    Process = $process
                    Product = $detectedProduct
                    Name = $process.ProcessName
                    Id = $process.Id
                    Path = "无法获取路径"
                }
            }
        }
    }
    
    if ($runningProcesses.Count -gt 0) {
        # 提取不重复的产品名称
        $uniqueProducts = $runningProcesses | ForEach-Object { $_.Product } | Sort-Object | Get-Unique
        $productList = $uniqueProducts -join ", "
        
        Write-Log "发现以下JetBrains软件正在运行:" "Red" "⚠️"
        foreach ($procInfo in $runningProcesses) {
            Write-Log "  - $($procInfo.Product) (进程: $($procInfo.Name), PID: $($procInfo.Id))" "Yellow" "📱"
        }
        
        Write-Log "请关闭 【$productList】 软件后按回车键继续..." "Red" "⏸️"
        $null = Read-Host "   按回车键继续"
        
        # 递归检查，直到所有进程关闭
        return Check-RunningProcesses
    }
    
    Write-Log "未发现正在运行的JetBrains软件，继续激活流程" "Green" "✅"
    Start-Sleep -Seconds 1
    return $true
}

# 初始化系统（清理环境变量）- 增强版
function Initialize-System {
    Show-Header
    Write-Log "正在初始化激活环境..." "Cyan" "🔧"
    
    $totalProducts = $script:jetbrainsProducts.Count
    $currentProduct = 0
    $cleanedCount = 0
    
    foreach ($product in $script:jetbrainsProducts) {
        $currentProduct++
        $percent = [math]::Round(($currentProduct / $totalProducts) * 100, 0)
        
        Write-ProgressBar -percent $percent -status "初始化中 ($currentProduct/$totalProducts)" -emoji "🧹"
        
        $envVar = $product.envVar
        
        # 只清理旧的无效环境变量，不再清理所有环境变量
        # 这样可以在多软件共存时保留其他软件的配置
        $currentValue = [Environment]::GetEnvironmentVariable($envVar, "User")
        if (-not [string]::IsNullOrEmpty($currentValue) -and -not (Test-Path $currentValue)) {
            [Environment]::SetEnvironmentVariable($envVar, $null, "User")
            $cleanedCount++
        }
        
        # 清理系统环境变量（需要管理员权限）
        $systemValue = [Environment]::GetEnvironmentVariable($envVar, "Machine")
        if (-not [string]::IsNullOrEmpty($systemValue) -and -not (Test-Path $systemValue)) {
            [Environment]::SetEnvironmentVariable($envVar, $null, "Machine")
            $cleanedCount++
        }
    }
    
    # 完成进度条
    Write-Host ""  # 换行
    
    if ($cleanedCount -gt 0) {
        Write-Log "初始化完成，清理了 $cleanedCount 个无效环境变量" "Green" "✅"
    } else {
        Write-Log "初始化完成，无需清理" "Green" "✅"
    }
    Start-Sleep -Seconds 1
}

# 创建工作目录（增强版，带杀毒软件检测）
function Create-WorkDirectory {
    Show-Header
    Write-Log "正在创建工作目录..." "Cyan" "📁"
    
    # 如果目录已存在，先删除
    if (Test-Path $script:work_dir) {
        try {
            Remove-Item -Path $script:work_dir -Recurse -Force -ErrorAction Stop
            Write-Log "清理旧目录成功" "Yellow" "🗑️"
        } catch {
            Write-Log "清理目录失败，可能被360安全软件阻止: $($_.Exception.Message)" "Red" "❌"
            Write-Log "请检查360安全软件是否阻止了文件操作" "Yellow" "🛡️"
            
            $choice = Read-Host "是否重试？(Y-重试/N-退出)"
            if ($choice -match "^[Yy]") {
                return Create-WorkDirectory
            } else {
                return $false
            }
        }
    }
    
    # 创建新目录
    try {
        New-Item -Path $script:work_dir -ItemType Directory -Force | Out-Null
        New-Item -Path $script:config_dir -ItemType Directory -Force | Out-Null
        New-Item -Path $script:plugins_dir -ItemType Directory -Force | Out-Null
        New-Item -Path $script:keys_dir -ItemType Directory -Force | Out-Null
        Write-Log "工作目录创建成功: $script:work_dir" "Green" "✅"
        return $true
    } catch {
        Write-Log "创建目录失败，可能被360安全软件阻止: $($_.Exception.Message)" "Red" "❌"
        Write-Log "请暂时退出360安全软件后重试" "Yellow" "🛡️"
        
        $choice = Read-Host "是否重试？(Y-重试/N-退出)"
        if ($choice -match "^[Yy]") {
            return Create-WorkDirectory
        } else {
            return $false
        }
    }
}

# 下载文件（显示整体进度）- 增强版
function Copy-Files-From-Local {
    Show-Header
    Write-Log "正在从本地复制文件..." "Cyan" "📥"

    # 检查 files 目录是否存在
    if (-not (Test-Path $script:files_dir)) {
        Write-Log "错误：找不到 files 目录: $script:files_dir" "Red" "❌"
        return $false
    }

    # 创建必要的目录结构
    Create-Directory-Structure

    try {
        # 复制整个 files 目录到工作目录
        $items = Get-ChildItem -Path $script:files_dir -Recurse
        $totalItems = $items.Count
        $currentItem = 0

        foreach ($item in $items) {
            $currentItem++
            $percent = [math]::Round(($currentItem / $totalItems) * 100, 0)
            Write-ProgressBar -percent $percent -status "复制中 ($currentItem/$totalItems)" -emoji "📥"

            $relativePath = $item.FullName.Substring($script:files_dir.Length + 1)
            $destination = Join-Path $script:work_dir $relativePath

            if ($item.PSIsContainer) {
                if (-not (Test-Path $destination)) {
                    New-Item -ItemType Directory -Path $destination -Force | Out-Null
                }
            } else {
                Copy-Item -Path $item.FullName -Destination $destination -Force
            }
        }

        Write-Host ""
        Write-Log "文件复制完成" "Green" "✅"
        return $true
    } catch {
        Write-Log "文件复制失败: $($_.Exception.Message)" "Red" "❌"
        return $false
    }
}

function Download-Files-With-Progress {
    # 重定向到本地复制函数
    return Copy-Files-From-Local
}

# 保留原始下载函数签名以兼容性（实际不再使用）
function Download-File-With-Retry-Original {
    param(
        [string]$Url,
        [string]$OutputPath,
        [string]$FileName,
        [int]$MaxRetries = 3
    )

    # 此函数已废弃，仅保留以避免脚本错误
    return @{ Success = $false; Error = "离线版本不支持下载" }
        
        if ($downloadResult.Success) {
            # 验证文件是否被360安全软件删除
            if (-not (Test-File-Integrity -FilePath $output -FileName $file)) {
                $errorCount++
                $failedFiles += @{
                    File = $file
                    Error = "文件可能被360安全软件删除"
                }
            } else {
                $successCount++
            }
        } else {
            $errorCount++
            $failedFiles += @{
                File = $file
                Error = $downloadResult.Error
            }
        }
    }
    
    # 完成进度条
    Write-Host ""  # 换行
    
    # 显示下载结果
    Show-Download-Result -SuccessCount $successCount -ErrorCount $errorCount -FailedFiles $failedFiles -TotalFiles $totalFiles
    
    # 如果有文件下载失败，询问用户是否继续
    if ($errorCount -gt 0) {
        Write-Log "有 $errorCount 个文件初始化失败，激活可能不完整" "Red" "⚠️"
        Write-Log "可能是360安全软件阻止了文件下载或删除文件" "Yellow" "🛡️"
        
        # 显示关键文件检查
        $criticalFilesMissing = Check-Critical-Files
        
        if ($criticalFilesMissing) {
            Write-Log "关键文件缺失，无法继续激活" "Red" "❌"
            Write-Log "请退出360安全软件后重新运行脚本" "Yellow" "💡"
            
            $choice = Read-Host "是否重试下载？(Y-重试/N-退出)"
            if ($choice -match "^[Yy]") {
                return Download-Files-With-Progress
            } else {
                return $false
            }
        } else {
            Write-Log "虽然部分文件初始化失败，但关键文件存在，可以继续" "Yellow" "⚠️"
            $choice = Read-Host "是否继续激活？(Y/N)"
            if ($choice -notmatch "^[Yy]") {
                return $false
            }
        }
    }
    
    Write-Log "激活完成，开始部署..." "Green" "✅"
    Start-Sleep -Seconds 1
    return $true
}

# 创建目录结构
function Create-Directory-Structure {
    try {
        if (-not (Test-Path $script:work_dir)) {
            New-Item -Path $script:work_dir -ItemType Directory -Force | Out-Null
        }
        if (-not (Test-Path $script:config_dir)) {
            New-Item -Path $script:config_dir -ItemType Directory -Force | Out-Null
        }
        if (-not (Test-Path $script:plugins_dir)) {
            New-Item -Path $script:plugins_dir -ItemType Directory -Force | Out-Null
        }
        if (-not (Test-Path $script:keys_dir)) {
            New-Item -Path $script:keys_dir -ItemType Directory -Force | Out-Null
        }
    } catch {
        Write-Log "创建目录结构失败，可能被360安全软件阻止: $($_.Exception.Message)" "Red" "❌"
        throw
    }
}

# 验证文件完整性
function Test-File-Integrity {
    param(
        [string]$FilePath,
        [string]$FileName
    )
    
    if (-not (Test-Path $FilePath)) {
        return $false
    }
    
    $fileInfo = Get-Item $FilePath
    
    # 检查文件大小
    if ($fileInfo.Length -eq 0) {
        return $false
    }
    
    # 关键文件特定检查
    switch ($FileName) {
        "ja-netfilter.jar" { 
            # JAR文件应该有合理的大小
            if ($fileInfo.Length -lt 1024) { return $false }
        }
        { $_ -match "\.jar$" } { 
            if ($fileInfo.Length -lt 100) { return $false }
        }
        { $_ -match "\.key$" } { 
            if ($fileInfo.Length -lt 10) { return $false }
        }
        "激活码.txt" { 
            if ($fileInfo.Length -lt 10) { return $false }
        }
    }
    
    return $true
}

# 显示下载结果
function Show-Download-Result {
    param(
        [int]$SuccessCount,
        [int]$ErrorCount,
        [array]$FailedFiles,
        [int]$TotalFiles
    )
    
    Write-Host ""
    Write-Host "══════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Log "激活完成统计:" "Cyan" "📊"
    Write-Log "总文件数: $TotalFiles" "White" "   "
    Write-Log "成功: $SuccessCount" "Green" "✅"
    
    if ($ErrorCount -gt 0) {
        Write-Log "失败: $ErrorCount" "Red" "❌"
        Write-Host ""
        Write-Log "如果失败文件较多，可能是360安全软件阻止" "Yellow" "🛡️"
        Write-Log "建议暂时退出360安全软件后重试" "Yellow" "💡"
    } else {
        Write-Log "失败: $ErrorCount" "Green" "✅"
    }
    
    Write-Host ""
}

# 检查关键文件是否存在
function Check-Critical-Files {
    $criticalFiles = @(
        "ja-netfilter.jar",
        "config/dns.conf",
        "plugins/dns.jar",
        "激活码.txt"
    )
    
    $missingCriticalFiles = @()
    
    foreach ($file in $criticalFiles) {
        # 根据文件类型确定保存路径
        if ($file -match "^config/") {
            $path = "$script:config_dir\" + ($file -replace "^config/", "")
        } elseif ($file -match "^plugins/") {
            $path = "$script:plugins_dir\" + ($file -replace "^plugins/", "")
        } else {
            $path = "$script:work_dir\$file"
        }
        
        if (-not (Test-Path $path)) {
            $missingCriticalFiles += $file
            Write-Log "关键文件缺失: $file" "Red" "❌"
            Write-Log "  可能是360安全软件删除了文件" "Yellow" "🛡️"
        } else {
            # 验证文件完整性
            if (-not (Test-File-Integrity -FilePath $path -FileName $file)) {
                $missingCriticalFiles += $file
                Write-Log "关键文件损坏: $file" "Red" "❌"
                Write-Log "  可能是360安全软件破坏了文件" "Yellow" "🛡️"
            }
        }
    }
    
    return ($missingCriticalFiles.Count -gt 0)
}

# 多用户环境文件部署函数（增强版，基于.home文件）
function Multi-User-File-Deployment {
    Show-Header
    Write-Log "整理中...请勿退出..." "Cyan" "🔧"
    Write-Log "可能需要1-3分钟左右，请耐心等待..." "Green" "⚡"
    
    # 检查关键文件是否被安全软件删除
    if (-not (Test-Critical-Files-Before-Deployment)) {
        Write-Log "关键文件缺失，无法继续部署" "Red" "❌"
        Write-Log "可能是安全软件删除了关键文件" "Yellow" "🛡️"
        
        $choice = Read-Host "是否重新下载文件？(Y-重新下载/N-退出)"
        if ($choice -match "^[Yy]") {
            if (Download-Files-With-Progress) {
                return Multi-User-File-Deployment
            } else {
                return $false
            }
        } else {
            return $false
        }
    }
    
    # 获取所有用户目录
    $usersPath = "C:\Users"
    $userDirs = Get-ChildItem -Path $usersPath -Directory | Where-Object { 
        $_.Name -notmatch "Default|Public|All Users|Default User|desktop.ini"
    }
    
    if ($userDirs.Count -eq 0) {
        Write-Log "未找到任何用户目录" "Red" "❌"
        return $false
    }
    
    # 扫描所有用户目录，查找包含JetBrains配置的用户
    $usersWithJetBrains = @()
    $currentUser = [Environment]::UserName
    
    foreach ($userDir in $userDirs) {
        $userName = $userDir.Name
        $jetbrainsPath = "C:\Users\$userName\AppData\Roaming\JetBrains"
        
        if (Test-Path $jetbrainsPath) {
            # 获取该用户的JetBrains产品目录数量
            $productDirs = Get-ChildItem -Path $jetbrainsPath -Directory -ErrorAction SilentlyContinue | Where-Object { 
                $_.Name -match "^[a-zA-Z]+[0-9]{4}\.[0-9]"
            }
            
            if ($productDirs.Count -gt 0) {
                $isCurrentUser = ($userName -eq $currentUser)
                
                $usersWithJetBrains += @{
                    UserName = $userName
                    IsCurrentUser = $isCurrentUser
                    JetBrainsPath = $jetbrainsPath
                    ProductDirs = $productDirs
                    ProductCount = $productDirs.Count
                }
            }
        }
    }
    
    # 存储环境变量设置信息
    $envVarsToSet = @()
    $deployedProducts = @()
    
    if ($usersWithJetBrains.Count -gt 0) {
        # 如果有多个用户包含JetBrains配置，让用户选择
        if ($usersWithJetBrains.Count -gt 1) {
            $selectedUsers = Select-JetBrains-Users -UsersWithJetBrains $usersWithJetBrains
            if ($selectedUsers.Count -eq 0) {
                Write-Log "未选择任何用户，退出部署" "Yellow" "🚫"
                return $false
            }
        } else {
            # 如果只有一个用户，自动选择
            $selectedUsers = $usersWithJetBrains
        }
        
        # 开始部署文件
        $totalUsers = $selectedUsers.Count
        $currentUserIndex = 0
        $totalSuccess = 0
        $totalFailed = 0
        
        foreach ($userInfo in $selectedUsers) {
            $currentUserIndex++
            $userName = $userInfo.UserName
            $productDirs = $userInfo.ProductDirs
            
            $userSuccess = 0
            $userFailed = 0
            
            foreach ($dir in $productDirs) {
                $dirName = $dir.Name
                
                # 从目录名提取产品名称
                $productName = Extract-Product-Name -DirectoryName $dirName
                
                if (-not $productName) {
                    $userFailed++
                    continue
                }
                
                # 记录已部署的产品
                if (-not ($deployedProducts -contains $productName)) {
                    $deployedProducts += $productName
                }
                
                # 部署文件
                $deployResult = Deploy-Files-For-Product -ProductName $productName -TargetDir $dir.FullName -UserName $userName
                
                if ($deployResult.Success) {
                    # 收集环境变量信息
                    $envVarInfo = @{
                        ProductName = $productName
                        UserName = $userName
                        VmOptionsPath = $deployResult.VmOptionsPath
                        EnvVarName = $deployResult.EnvVarName
                        IsCurrentUser = $userInfo.IsCurrentUser
                    }
                    $envVarsToSet += $envVarInfo
                    
                    $userSuccess++
                } else {
                    $userFailed++
                }
            }
            
            $totalSuccess += $userSuccess
            $totalFailed += $userFailed
        }
    }
    
    # 通过.home文件查找其他安装目录
    $installationDirectories = Get-Installation-Paths-From-Home-Files -UserDirs $userDirs -ExcludeProducts $deployedProducts
    
    # 处理安装目录部署
    $installationEnvVars = Deploy-To-Installation-Directories -Installations $installationDirectories
    
    # 合并环境变量信息
    if ($installationEnvVars.Count -gt 0) {
        $envVarsToSet += $installationEnvVars
    }
    
    # 如果没有任何部署成功
    if ($envVarsToSet.Count -eq 0) {
        Write-Log "未在找到任何JetBrains产品相关的软件" "Red" "❌"
        Write-Log "请确保已安装并至少运行过一次JetBrains软件" "Yellow" "💡"
        Write-Log "解决方法：1、先安装你要激活的软件。" "Green" "💡✅"
        Write-Log "2、软件安装后至少先打开一次软件后再激活" "Green" "💡"
        return $false
    }
    
    # 设置环境变量
    if ($envVarsToSet.Count -gt 0) {
        Set-Environment-Variables -EnvVarsInfo $envVarsToSet
    }
    
    # 显示最终部署结果
    Write-Host ""
    Write-Host "══════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Log "多用户激活完成统计:" "Cyan" "📊"
    Write-Log "总成功: $($envVarsToSet.Count)" "Green" "✅"
    
    Write-Log "所有软件激活成功！" "Green" "🎉"
    return $true
}

# 检查部署前的关键文件
function Test-Critical-Files-Before-Deployment {
    $criticalFiles = @(
        @{Name = "ja-netfilter.jar"; Path = "$script:work_dir\ja-netfilter.jar"},
        @{Name = "激活码.txt"; Path = "$script:work_dir\激活码.txt"}
    )
    
    # 添加所有key文件
    $keyFiles = Get-ChildItem -Path "$script:keys_dir\*.key" -ErrorAction SilentlyContinue
    foreach ($keyFile in $keyFiles) {
        $criticalFiles += @{Name = $keyFile.Name; Path = $keyFile.FullName}
    }
    
    $missingFiles = @()
    
    foreach ($file in $criticalFiles) {
        if (-not (Test-Path $file.Path)) {
            $missingFiles += $file.Name
        } else {
            # 验证文件大小
            $fileInfo = Get-Item $file.Path
            if ($fileInfo.Length -eq 0) {
                $missingFiles += $file.Name
            }
        }
    }
    
    if ($missingFiles.Count -gt 0) {
        Write-Log "共发现 $($missingFiles.Count) 个关键文件缺失或损坏" "Red" "❌"
        return $false
    }
    
    return $true
}

# 选择包含JetBrains配置的用户
function Select-JetBrains-Users {
    param([array]$UsersWithJetBrains)
    
    Show-Header
    Write-Log "检测到多个用户包含JetBrains配置，请选择:" "Cyan" "👥"
    Write-Host ""
    
    # 显示用户列表
    $index = 1
    foreach ($userInfo in $UsersWithJetBrains) {
        $userName = $userInfo.UserName
        $productCount = $userInfo.ProductCount
        $isCurrent = $userInfo.IsCurrentUser
        $status = if ($isCurrent) { "[当前用户]" } else { "" }
        
        Write-Host "  $index. " -NoNewline -ForegroundColor White
        Write-Host "$userName " -NoNewline -ForegroundColor Green
        Write-Host "$status " -NoNewline -ForegroundColor Cyan
        Write-Host "- $productCount 个JetBrains产品" -ForegroundColor White
        
        $index++
    }
    
    Write-Host ""
    Write-Host "  A. " -NoNewline -ForegroundColor White
    Write-Host "所有用户" -ForegroundColor Yellow
    
    Write-Host ""
    
    # 获取用户选择
    do {
        $choice = Read-Host "请选择用户编号 (1-$($UsersWithJetBrains.Count)) 或 A (所有用户)"
        
        if ($choice -eq "A" -or $choice -eq "a") {
            Write-Log "已选择所有用户" "Green" "✅"
            return $UsersWithJetBrains
        }
        
        if ($choice -match "^[1-9]\d*$" -and [int]$choice -ge 1 -and [int]$choice -le $UsersWithJetBrains.Count) {
            $selectedUser = $UsersWithJetBrains[[int]$choice - 1]
            Write-Log "已选择用户: $($selectedUser.UserName)" "Green" "✅"
            return @($selectedUser)
        } else {
            Write-Log "无效选择，请重新输入" "Red" "❌"
        }
    } while ($true)
}

# 从目录名提取产品名称
function Extract-Product-Name {
    param([string]$DirectoryName)
    
    # 常见JetBrains产品名称映射
    $productPatterns = @{
        "IntelliJIdea" = "idea"
        "PyCharm" = "pycharm"
        "PhpStorm" = "phpstorm"
        "WebStorm" = "webstorm"
        "CLion" = "clion"
        "Rider" = "rider"
        "GoLand" = "goland"
        "DataGrip" = "datagrip"
        "RubyMine" = "rubymine"
        "AppCode" = "appcode"
        "DataSpell" = "dataspell"
        "RustRover" = "rustrover"
    }
    
    foreach ($pattern in $productPatterns.Keys) {
        if ($DirectoryName -match $pattern) {
            return $productPatterns[$pattern]
        }
    }
    
    return $null
}

# 为特定产品部署文件（增强版）
function Deploy-Files-For-Product {
    param(
        [string]$ProductName,
        [string]$TargetDir,
        [string]$UserName
    )
    
    # 构建源文件路径
    $sourceKeyFile = "$script:keys_dir\$ProductName.key"
    $sourceVmOptionsFile = "$script:keys_dir\$ProductName`64.exe.vmoptions"
    
    # 构建目标文件路径
    $targetKeyFile = "$TargetDir\$ProductName.key"
    $targetVmOptionsFile = "$TargetDir\$ProductName`64.exe.vmoptions"
    
    # 检查源文件是否存在
    if (-not (Test-Path $sourceKeyFile)) {
        return @{ Success = $false; Error = "Key文件不存在" }
    }
    
    if (-not (Test-Path $sourceVmOptionsFile)) {
        return @{ Success = $false; Error = "VmOptions文件不存在" }
    }
    
    # 确保目标目录存在
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }
    
    # 检查目标目录写入权限
    try {
        $testFile = "$TargetDir\write_test.tmp"
        $null = New-Item -Path $testFile -ItemType File -Force -ErrorAction Stop
        Remove-Item -Path $testFile -Force -ErrorAction SilentlyContinue
    } catch {
        return @{ Success = $false; Error = "无写入权限" }
    }
    
    # 备份原有文件
    if (Test-Path $targetKeyFile) {
        $backupKey = "$targetKeyFile.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
        try {
            Copy-Item -Path $targetKeyFile -Destination $backupKey -Force
        } catch {
            # 忽略备份错误
        }
    }
    
    if (Test-Path $targetVmOptionsFile) {
        $backupVmOptions = "$targetVmOptionsFile.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
        try {
            Copy-Item -Path $targetVmOptionsFile -Destination $backupVmOptions -Force
        } catch {
            # 忽略备份错误
        }
    }
    
    # 复制文件
    try {
        Copy-Item -Path $sourceKeyFile -Destination $targetKeyFile -Force -ErrorAction Stop
        Copy-Item -Path $sourceVmOptionsFile -Destination $targetVmOptionsFile -Force -ErrorAction Stop
        
        # 验证文件是否成功复制
        if ((Test-Path $targetKeyFile) -and (Test-Path $targetVmOptionsFile)) {
            # 获取环境变量名
            $envVarName = Get-Product-EnvVar-Name -ProductName $ProductName
            
            return @{ 
                Success = $true; 
                VmOptionsPath = $targetVmOptionsFile;
                EnvVarName = $envVarName
            }
        } else {
            return @{ Success = $false; Error = "文件复制验证失败" }
        }
        
    } catch {
        return @{ Success = $false; Error = $_.Exception.Message }
    }
}

# 根据产品名获取环境变量名
function Get-Product-EnvVar-Name {
    param([string]$ProductName)
    
    foreach ($product in $script:jetbrainsProducts) {
        if ($product.name -eq $ProductName) {
            return $product.envVar
        }
    }
    
    # 默认格式：产品名大写 + _VM_OPTIONS
    return "$($ProductName.ToUpper())_VM_OPTIONS"
}

# 设置环境变量（简化版，只显示进度条）
function Set-Environment-Variables {
    param([array]$EnvVarsInfo)
    
    $envVarsSet = @{}
    $totalVars = 0
    $currentVar = 0
    
    # 计算需要设置的环境变量总数
    foreach ($envVarInfo in $EnvVarsInfo) {
        $envVarName = $envVarInfo.EnvVarName
        if (-not $envVarsSet.ContainsKey($envVarName)) {
            $envVarsSet[$envVarName] = $true
            $totalVars++
        }
    }
    
    if ($totalVars -eq 0) {
        return
    }
    
    # 设置环境变量
    foreach ($envVarInfo in $EnvVarsInfo) {
        $envVarName = $envVarInfo.EnvVarName
        $vmOptionsPath = $envVarInfo.VmOptionsPath
        $productName = $envVarInfo.ProductName
        $userName = $envVarInfo.UserName
        $isCurrentUser = $envVarInfo.IsCurrentUser
        
        # 避免重复设置相同的环境变量
        if (-not $envVarsSet.ContainsKey($envVarName)) {
            continue
        }
        
        $currentVar++
        $percent = [math]::Round(($currentVar / $totalVars) * 100, 0)
        
        Write-ProgressBar -percent $percent -status "正在验证是否激活成功... ($currentVar/$totalVars)" -emoji "⚙️"
        
        # 设置用户环境变量
        if ($isCurrentUser) {
            try {
                [Environment]::SetEnvironmentVariable($envVarName, $vmOptionsPath, "User")
            } catch {
                # 错误信息仍然显示
                Write-Log "  用户环境初始化失败: $envVarName - $($_.Exception.Message)" "Red" "❌"
                Write-Log "  可能是安全软件阻止了某些设置" "Yellow" "🛡️"
            }
        }
        
        # 设置系统环境变量
        try {
            [Environment]::SetEnvironmentVariable($envVarName, $vmOptionsPath, "Machine")
        } catch {
            # 错误信息仍然显示
            Write-Log "  系统环境初始化失败: $envVarName - $($_.Exception.Message)" "Red" "❌"
            Write-Log "  可能是安全软件阻止了某些设置" "Yellow" "🛡️"
        }
        
        # 从待处理列表中移除
        $envVarsSet.Remove($envVarName)
    }
    
    # 完成进度条
    Write-Host ""  # 换行
}

# 通过.home文件获取安装路径（高效方法）
function Get-Installation-Paths-From-Home-Files {
    param([array]$UserDirs, [array]$ExcludeProducts = @())
    
    $jetbrainsInstallations = @()
    
    foreach ($userDir in $UserDirs) {
        $userName = $userDir.Name
        $localJetBrainsPath = "C:\Users\$userName\AppData\Local\JetBrains"
        
        if (-not (Test-Path $localJetBrainsPath)) {
            continue
        }
        
        # 获取Local目录下的所有产品目录
        $productDirs = Get-ChildItem -Path $localJetBrainsPath -Directory -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -match "^[a-zA-Z]+[0-9]{4}\.[0-9]"
        }
        
        foreach ($productDir in $productDirs) {
            $homeFile = Join-Path $productDir.FullName ".home"
            if (-not (Test-Path $homeFile)) {
                continue
            }
            
            $installPath = Get-Content $homeFile -ErrorAction SilentlyContinue
            if (-not $installPath -or -not (Test-Path $installPath)) {
                continue
            }
            
            $binPath = Join-Path $installPath "bin"
            if (-not (Test-Path $binPath)) {
                continue
            }
            
            # 从产品目录名提取产品名
            $productName = Extract-Product-Name -DirectoryName $productDir.Name
            if (-not $productName) {
                continue
            }
            
            # 排除已经部署的产品
            if ($ExcludeProducts -contains $productName) {
                continue
            }
            
            # 检查是否已经添加过相同产品的目录（避免重复）
            $alreadyAdded = $false
            foreach ($existing in $jetbrainsInstallations) {
                if ($existing.ProductName -eq $productName -and $existing.InstallPath -eq $installPath) {
                    $alreadyAdded = $true
                    break
                }
            }
            
            if (-not $alreadyAdded) {
                $jetbrainsInstallations += @{
                    ProductName = $productName
                    InstallPath = $installPath
                    BinPath = $binPath
                    UserName = $userName
                    Version = Extract-Version-From-Directory -DirectoryName $productDir.Name
                }
            }
        }
    }
    
    return $jetbrainsInstallations
}

# 从目录名提取版本号
function Extract-Version-From-Directory {
    param([string]$DirectoryName)
    
    if ($DirectoryName -match "[\\d]+\\.[\\d]+\\.?[\\d]*") {
        return $Matches[0]
    }
    
    return "unknown"
}

# 修改安装目录中的vmoptions文件
function Modify-Installation-VmOptions {
    param(
        [string]$ProductName,
        [string]$BinPath,
        [string]$InstallPath
    )
    
    # 根据产品名确定vmoptions文件名
    $vmOptionsFileName = Get-VmOptions-File-Name -ProductName $ProductName
    $vmOptionsFilePath = Join-Path $BinPath $vmOptionsFileName
    
    if (-not (Test-Path $vmOptionsFilePath)) {
        return @{ Success = $false; Error = "vmoptions文件不存在" }
    }
    
    try {
        # 读取现有内容
        $existingContent = Get-Content -Path $vmOptionsFilePath -ErrorAction Stop
        
        # 构建要添加的内容
        $newContent = Build-VmOptions-Content -ProductName $ProductName
        
        # 检查是否已经包含我们的配置
        $hasExistingConfig = $false
        foreach ($line in $existingContent) {
            if ($line -match "-javaagent.*ja-netfilter") {
                $hasExistingConfig = $true
                break
            }
        }
        
        if ($hasExistingConfig) {
            return @{ Success = $true; Skip = $true }
        }
        
        # 添加新内容（不加注释行）
        $updatedContent = @($existingContent) + $newContent
        
        # 备份原文件
        $backupPath = "$vmOptionsFilePath.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
        Copy-Item -Path $vmOptionsFilePath -Destination $backupPath -Force
        
        # 写入新内容
        Set-Content -Path $vmOptionsFilePath -Value $updatedContent -ErrorAction Stop
        
        return @{ Success = $true; FilePath = $vmOptionsFilePath }
        
    } catch {
        return @{ Success = $false; Error = $_.Exception.Message }
    }
}

# 根据产品名获取vmoptions文件名
function Get-VmOptions-File-Name {
    param([string]$ProductName)
    
    $vmOptionsFiles = @{
        "idea" = "idea64.exe.vmoptions"
        "pycharm" = "pycharm64.exe.vmoptions"
        "webstorm" = "webstorm64.exe.vmoptions"
        "phpstorm" = "phpstorm64.exe.vmoptions"
        "clion" = "clion64.exe.vmoptions"
        "rider" = "rider64.exe.vmoptions"
        "goland" = "goland64.exe.vmoptions"
        "datagrip" = "datagrip64.exe.vmoptions"
        "rubymine" = "rubymine64.exe.vmoptions"
        "appcode" = "appcode.vmoptions"
        "dataspell" = "dataspell64.exe.vmoptions"
        "rustrover" = "rustrover64.exe.vmoptions"
    }
    
    return $vmOptionsFiles[$ProductName]
}

# 构建vmoptions文件内容（去掉注释和引号）
function Build-VmOptions-Content {
    param([string]$ProductName)
    
    $jarPath = "$script:work_dir\ja-netfilter.jar"
    
    $content = @()
    $content += "--add-opens=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED"
    $content += "--add-opens=java.base/jdk.internal.org.objectweb.asm.tree=ALL-UNNAMED"
    $content += "-javaagent:$jarPath"
    
    return $content
}

# 处理其他盘符的安装目录部署
function Deploy-To-Installation-Directories {
    param([array]$Installations)
    
    if ($Installations.Count -eq 0) {
        return @()
    }
    
    $successCount = 0
    $failedCount = 0
    $envVarsInfo = @()
    
    foreach ($installation in $Installations) {
        $productName = $installation.ProductName
        $binPath = $installation.BinPath
        $installPath = $installation.InstallPath
        
        # 修改vmoptions文件
        $result = Modify-Installation-VmOptions -ProductName $productName -BinPath $binPath -InstallPath $installPath
        
        if ($result.Success) {
            if (-not $result.Skip) {
                $successCount++
                
                # 收集环境变量信息
                $envVarName = Get-Product-EnvVar-Name -ProductName $productName
                $envVarsInfo += @{
                    ProductName = $productName
                    UserName = "System"
                    VmOptionsPath = $result.FilePath
                    EnvVarName = $envVarName
                    IsCurrentUser = $true
                    IsInstallation = $true
                }
            }
        } else {
            $failedCount++
        }
    }
    
    return $envVarsInfo
}

# 显示完成界面
function Show-Completion {
    Show-Header
    Write-Host ""
    Write-Host "🎉 激活完成！" -ForegroundColor Green
    Write-Host "══════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Log "所需软件已激活成功，授权码剩余使用次数: $script:remainingUses" "Green" "✅"
    Write-Log "激活码放到您的桌面上了，打开激活码全部复制，在激活界面填写就行！" "Yellow" "🔄"
    Write-Log "感谢使用我们的激活服务" "Cyan" "🙏"
    Write-Host ""
    Write-Host "💡 温馨提示：" -ForegroundColor Yellow
    Write-Host "   - 2025.2以上版本需要打开软件输入激活码才可以，激活码已经帮您打开，您直接复制到软件里面就可以" -ForegroundColor Gray
    Write-Host "   - 桌面上生成了激活码.txt文件，您也可以手动打开激活码动复制就行！！" -ForegroundColor Gray
    Write-Host "   - 如果遇到问题，请联系淘宝店铺：猿码星球" -ForegroundColor Gray
    Write-Host ""
    Write-Host "按任意键退出..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# 主函数 - 多用户部署版
<#
    .SYNOPSIS
        JetBrains IDE 激活工具主函数
    
    .DESCRIPTION
        处理权限检查、提权、验证、部署等激活流程的核心函数
    
    .PARAMETER elevated
        内部使用，标识是否已获得管理员权限
    
    .PARAMETER silent
        静默模式，减少输出信息
#>
function Main {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$false)]
        [Alias('e')]
        [switch]$elevated = $false,
        
        [Parameter(Mandatory=$false)]
        [Alias('s')]
        [switch]$silent = $false
    )
    
    # 设置错误处理模式
    $ErrorActionPreference = 'Stop'
    
    # 记录开始时间用于性能跟踪
    $startTime = Get-Date
    
    # 检查是否是通过提权重新启动的
    $isElevatedRestart = $elevated
    if ($isElevatedRestart) {
        Write-Log "已获得管理员权限，继续执行..." "Green" "✅" -Silent:$silent
    } elseif ($args.Count -gt 0 -and $args[0] -eq "--elevated") {
        # 向后兼容旧版本的参数格式
        $isElevatedRestart = $true
        Write-Log "已获得管理员权限，继续执行..." "Green" "✅" -Silent:$silent
    }
    
    try {
        # 检查管理员权限
        $isAdmin = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        $isAdmin = $isAdmin.IsInRole([Security.Principal.WindowsBuiltInRole]"Administrator")
        
        if (-not $isAdmin) {
            Write-Log "需要管理员权限，正在提权..." "Yellow" "🔼" -Silent:$silent
            
            # 构建重新执行的命令 - 使用本地脚本
            $scriptPath = $MyInvocation.MyCommand.Path
            $elevatedCommand = @"
try {
    Write-Host "正在以管理员权限重新启动..." -ForegroundColor Yellow
    & '$scriptPath' -elevated
} catch {
    Write-Host "提权后执行失败: " -ForegroundColor Red -NoNewline
    Write-Host `$_.Exception.Message -ForegroundColor Red
    pause
}
"@

            # 启动提权进程
            Start-Process powershell.exe -ArgumentList "-ExecutionPolicy Bypass -Command", $elevatedCommand -Verb RunAs -WindowStyle Normal
            return
        }
        
        # 检查杀毒软件干扰
        if (-not (Check-Antivirus-Interference -Silent:$silent)) {
            Write-Log "激活流程终止" "Red" "🚫" -Silent:$silent
            Write-Log "请关闭安全软件后重新运行脚本" "Yellow" "🛡️" -Silent:$silent
            Start-Sleep -Seconds 3
            return
        }
        
        # 如果不是通过提权重新启动的，进行授权码验证
        
        # 检查是否有JetBrains软件正在运行
        if (-not (Check-RunningProcesses -Silent:$silent)) {
            return
        }
        
        # 初始化系统（清理环境变量）
        Initialize-System -Silent:$silent
        
        # 创建工作目录
        if (-not (Create-WorkDirectory)) {
            Write-Log "无法创建工作目录，退出脚本" "Red" "❌" -Silent:$silent
            return
        }
        
        # 下载文件
        if (-not (Download-Files-With-Progress -Silent:$silent)) {
            Write-Log "文件下载失败，激活流程终止" "Red" "❌" -Silent:$silent
            Write-Log "请检查网络连接后重试" "Yellow" "🌐" -Silent:$silent
            Start-Sleep -Seconds 3
            return
        }
        
        # 使用多用户文件部署
        if (-not (Multi-User-File-Deployment -Silent:$silent)) {
            Write-Log "看上面绿色的解决方法!!!" "Yellow" "⚠️" -Silent:$silent
            Write-Log "看上面绿色的解决方法！" "Red" "🔍" -Silent:$silent
            Start-Sleep -Seconds 3
            return
        }
        
        # 复制激活码.txt到桌面并打开
        Copy-ActivationCode-To-Desktop -Silent:$silent
        
        # 显示完成界面
        Show-Completion -Silent:$silent
        
        # 记录执行时间
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        Write-Log "激活过程完成，总耗时: " -NoNewline -Silent:$silent
        Write-Log "{0:F2} 秒" -f $duration -ForegroundColor Green -NoTimestamp -Silent:$silent
        
    } catch {
        # 全局错误处理
        $errorDetails = @{
            Message = $_.Exception.Message
            ScriptLine = $_.InvocationInfo.ScriptLineNumber
            Function = $_.InvocationInfo.MyCommand.Name
        }
        
        # 记录详细错误信息
        Write-Log "发生未处理的错误" "Red" "❌" -Silent:$silent
        Write-Log "错误: $($_.Exception.Message)" "Red" -NoTimestamp -Silent:$silent
        
        # 尝试记录到日志文件
        try {
            $logPath = "$env:APPDATA\JetBrainsActivation\error_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
            New-Item -Path (Split-Path $logPath -Parent) -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
            "[ERROR] $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $($errorDetails.Message)" | Out-File -FilePath $logPath -Append
            "[ERROR] 行号: $($errorDetails.ScriptLine), 函数: $($errorDetails.Function)" | Out-File -FilePath $logPath -Append
        } catch {
            # 忽略日志记录错误
        }
        
        Write-Log "请联系技术支持" "Yellow" "💡" -Silent:$silent
        Start-Sleep -Seconds 5
        return
    } finally {
        # 执行清理工作
        if (Test-Path variable:\script:work_dir) {
            Cleanup-TemporaryFiles -Directory $script:work_dir -Silent:$true
        }
    }
}

# 复制激活码.txt到桌面并打开
<#
    .SYNOPSIS
        将激活码文件复制到桌面并打开
    
    .DESCRIPTION
        从工作目录复制激活码文件到桌面，并尝试使用记事本打开
    
    .PARAMETER Silent
        静默模式开关
#>
function Copy-ActivationCode-To-Desktop {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$false)]
        [switch]$Silent = $false
    )
    
    Write-Log "正在处理激活码文件..." "Cyan" "📄" -Silent:$Silent
    
    try {
        # 获取桌面路径 - 支持不同系统环境
        $desktopPath = [Environment]::GetFolderPath([Environment+SpecialFolder]::Desktop)
        
        # 检查work_dir变量是否存在
        if (-not (Test-Path variable:\script:work_dir)) {
            Write-Log "工作目录变量未设置" "Red" "❌" -Silent:$Silent
            return $false
        }
        
        $sourceFile = "$script:work_dir\激活码.txt"
        $destFile = "$desktopPath\激活码.txt"
        
        if (Test-Path $sourceFile) {
            # 确保目标文件夹存在
            New-Item -Path (Split-Path $destFile -Parent) -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
            
            # 复制文件到桌面
            Copy-Item -Path $sourceFile -Destination $destFile -Force -ErrorAction Stop
            Write-Log "激活码.txt 已复制到桌面" "Green" "✅" -Silent:$Silent
            
            # 打开文件 - 添加超时处理
            $fileOpenJob = Start-Job -ScriptBlock {
                param($FilePath)
                try {
                    # 尝试使用默认程序打开
                    Start-Process -FilePath $FilePath -ErrorAction Stop
                    return $true
                } catch {
                    # 尝试使用记事本打开
                    try {
                        Start-Process -FilePath 'notepad.exe' -ArgumentList $FilePath -ErrorAction Stop
                        return $true
                    } catch {
                        return $false
                    }
                }
            } -ArgumentList $destFile
            
            # 等待作业完成，最多2秒
            $result = Wait-Job -Job $fileOpenJob -Timeout 2 | Receive-Job
            
            if ($result) {
                Write-Log "已自动打开激活码.txt" "Green" "📖" -Silent:$Silent
            } else {
                Write-Log "无法自动打开文件，请手动打开" "Yellow" "⚠️" -Silent:$Silent
            }
            
            # 清理作业
            Remove-Job -Job $fileOpenJob -Force -ErrorAction SilentlyContinue
            
            return $true
        } else {
            Write-Log "激活码.txt 文件未找到，无法复制到桌面" "Red" "❌" -Silent:$Silent
            Write-Log "可能是安全软件删除了文件" "Yellow" "🛡️" -Silent:$Silent
            return $false
        }
    } catch {
        Write-Log "复制或打开激活码文件失败: $($_.Exception.Message)" "Red" "❌" -Silent:$Silent
        Write-Log "请手动打开文件: $sourceFile" "Yellow" "💡" -Silent:$Silent
        return $false
    }
}

# 清理临时文件函数
<#
    .SYNOPSIS
        清理临时文件
    
    .DESCRIPTION
        安全地清理指定目录中的临时文件，避免锁定问题
    
    .PARAMETER Directory
        要清理的目录路径
    
    .PARAMETER Silent
        静默模式开关
#>
function Cleanup-TemporaryFiles {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$Directory,
        
        [Parameter(Mandatory=$false)]
        [switch]$Silent = $false
    )
    
    try {
        if (Test-Path $Directory) {
            # 获取并关闭可能锁定文件的进程
            $lockedProcesses = @('notepad', 'explorer')
            foreach ($proc in $lockedProcesses) {
                $processes = Get-Process -Name $proc -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -match $Directory }
                foreach ($p in $processes) {
                    try {
                        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
                    } catch {
                        # 忽略进程停止错误
                    }
                }
            }
            
            # 短暂延迟以确保文件解锁
            Start-Sleep -Milliseconds 300
            
            # 使用命令行删除以避免PowerShell锁定
            cmd.exe /c rd /s /q "$Directory" 2> $null
            
            # 确认删除
            if (-not (Test-Path $Directory)) {
                Write-Log "临时文件已清理" "Green" "✅" -Silent:$Silent
                return $true
            } else {
                Write-Log "临时文件清理失败，文件可能被锁定" "Yellow" "⚠️" -Silent:$Silent
                return $false
            }
        }
        return $true
    } catch {
        # 忽略清理错误，这不是关键操作
        return $false
    }
}

# 执行主函数
Main

