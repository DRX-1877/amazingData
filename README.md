# AmazingData SDK Mac 测试指南

## 📋 项目说明

本项目用于测试中国银河证券星耀数智 AmazingData SDK 在 macOS 系统上的兼容性。

## 🔍 SDK 信息

- **官方支持系统**: Linux (REDHAT 7.2/7.4/7.6), Windows 10 (64位)
- **Python版本**: 3.8 - 3.13
- **SDK版本**: 
  - tgw: 1.7.1
  - AmazingData: 1.0.24

## 💡 Mac 兼容性分析

### 可能可行的原因：
1. ✅ SDK使用 `none-any` wheel包，表示纯Python实现，无平台特定二进制
2. ✅ macOS 和 Linux 都是类Unix系统，API相似
3. ✅ Python跨平台特性

### 潜在风险：
1. ⚠️ 可能依赖Linux特定的系统库
2. ⚠️ 网络协议实现可能有平台差异
3. ⚠️ 官方未测试和支持Mac环境

## 🚀 安装步骤

### 1. 检查Python版本
```bash
python3 --version
# 确保是 3.8-3.13 之间
```

### 2. 安装SDK（需要先获取wheel文件）
```bash
# 安装 tgw
pip install tgw-1.7.1-py3-none-any.whl

# 安装 AmazingData（根据你的Python版本选择）
pip install AmazingData-1.0.24-cp38-none-any.whl   # Python 3.8
pip install AmazingData-1.0.24-cp39-none-any.whl   # Python 3.9
pip install AmazingData-1.0.24-cp310-none-any.whl  # Python 3.10
pip install AmazingData-1.0.24-cp311-none-any.whl  # Python 3.11
pip install AmazingData-1.0.24-cp312-none-any.whl  # Python 3.12
pip install AmazingData-1.0.24-cp313-none-any.whl  # Python 3.13
```

### 3. 运行测试脚本
```bash
python3 test_amazingdata.py
```

## 📝 测试脚本说明

`test_amazingdata.py` 会执行以下测试：

1. **系统信息检查** - 显示当前系统和Python环境
2. **模块导入测试** - 验证SDK是否能正常导入
3. **基本功能测试** - 检查主要API是否可用
4. **连接测试提示** - 提供实际连接测试的代码示例

## 📖 基本使用示例

```python
import AmazingData

# 登录
result = AmazingData.login(
    username='your_username',
    password='your_password',
    server='server_address'
)

# 查询股票实时快照
snapshot = AmazingData.get_stock_snapshot(
    code='000001.SZ'
)

# 查询历史K线
kline = AmazingData.get_kline(
    code='000001.SZ',
    start_date='20240101',
    end_date='20240131',
    period='1d'
)

# 登出
AmazingData.logout()
```

## 🔎 GitHub 搜索结果

**搜索状态**: 未找到公开的使用案例

可能的原因：
1. 🔒 这是券商内部或机构专用SDK，使用者较少
2. 🔒 使用者的代码在私有仓库中
3. 🔒 需要官方授权才能使用，限制了传播范围

**建议**:
- 联系银河证券官方获取更多使用案例
- 加入相关的量化交易社区询问
- 查看官方文档中的示例代码

## ⚙️ 如果Mac上无法运行的替代方案

### 方案1: Docker (推荐)
```bash
# 使用Linux容器
docker run -it --rm \
  -v $(pwd):/workspace \
  python:3.12-slim bash

# 在容器内安装SDK
pip install tgw-1.7.1-py3-none-any.whl
pip install AmazingData-1.0.24-cp312-none-any.whl
```

### 方案2: 虚拟机
- VMware Fusion / Parallels Desktop
- 安装 Ubuntu 或 CentOS
- 在虚拟机中运行SDK

### 方案3: 云服务器
- 租用Linux云服务器（阿里云/腾讯云）
- 远程开发和运行

## 📚 主要功能模块

根据开发手册，SDK提供以下功能：

### 基础数据
- 证券信息查询
- 代码表查询
- 复权因子
- 交易日历

### 行情数据
- 实时快照（股票/指数/期货/ETF/可转债等）
- 历史快照
- K线数据

### 财务数据
- 资产负债表
- 现金流量表
- 利润表
- 业绩快报/预告

### 其他数据
- 股东股本数据
- 融资融券数据
- 龙虎榜/大宗交易
- 期权数据
- ETF数据
- 可转债数据

## 📞 获取帮助

1. **官方支持**: 联系中国银河证券技术支持
2. **文档**: 参考 `AmazingData开发手册.pdf`
3. **测试**: 运行 `test_amazingdata.py` 进行兼容性测试

## ⚠️ 免责声明

- 本测试脚本仅用于技术验证
- 实际使用前请联系官方确认Mac支持情况
- 金融数据使用需遵守相关法律法规
- 使用SDK需要官方授权

## 📄 文件清单

```
.
├── README.md                    # 本文件
├── test_amazingdata.py         # 测试脚本
├── AmazingData开发手册.pdf      # 官方开发手册
└── amazingdata_manual.txt      # 提取的文本版手册
```

## 🎯 下一步

1. ✅ 已创建测试脚本
2. ⬜ 获取SDK的wheel文件
3. ⬜ 运行测试验证兼容性
4. ⬜ 如果成功，开始开发量化策略
5. ⬜ 如果失败，选择替代方案（Docker/虚拟机）

---

**最后更新**: 2026-02-24

