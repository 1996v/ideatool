# JetBrains 离线激活工具

完全离线的 JetBrains 全系列产品激活工具，无需联网即可使用。

## 支持的产品

- IntelliJ IDEA
- PyCharm
- WebStorm
- PhpStorm
- GoLand
- CLion
- Rider
- DataGrip
- RubyMine
- AppCode
- DataSpell
- RustRover

## 使用方法

### 1. 克隆仓库

```bash
git clone <your-repo-url>
cd ideatool
```

### 2. 运行激活脚本

右键点击 `activate.ps1`，选择"使用 PowerShell 运行"

或在 PowerShell 中执行：

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\activate.ps1"
```

### 3. 按照提示操作

脚本会自动：
- 复制破解文件到系统目录
- 配置环境变量
- 生成激活码

## 系统要求

- Windows 7/8/10/11
- PowerShell 5.0+
- 管理员权限

## 目录结构

```
ideatool/
├── activate.ps1          # 激活脚本
├── files/                # 破解文件目录
│   ├── ja-netfilter.jar
│   ├── 激活码.txt
│   ├── config/
│   ├── plugins/
│   └── keys/
└── README.md
```

## 注意事项

⚠️ **重要提示**：
- 本工具仅供学习研究使用
- 请支持正版软件
- 使用前请关闭杀毒软件
- 需要以管理员身份运行

## 常见问题

**Q: 提示找不到 files 目录？**
A: 确保 files 目录与 activate.ps1 在同一目录下

**Q: 激活失败？**
A: 关闭360等杀毒软件，以管理员身份重新运行

**Q: 可以移动到其他目录吗？**
A: 可以，只要保持 files 目录与脚本在一起即可

## 许可证

仅供学习研究使用，请勿用于商业用途。
