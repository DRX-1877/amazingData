# 登录测试指南

## ⚠️ 当前状态

由于AmazingData SDK不支持macOS，需要在Linux环境中运行。

## 🐳 方案1: 使用Docker/Colima

### 启动Docker环境

你的系统使用的是Colima，需要先启动：

```bash
# 启动Colima
colima start

# 或者如果使用Docker Desktop
# 打开 Docker Desktop 应用
```

### 构建并运行

```bash
# 构建镜像
docker build -t amazingdata-sdk .

# 运行登录测试（交互式）
docker run -it --rm amazingdata-sdk python test_login.py
```

## 🖥️ 方案2: 直接在Linux系统上测试

如果你有Linux系统或虚拟机：

```bash
# 激活虚拟环境
source venv/bin/activate

# 运行登录测试
python test_login.py
```

## 📝 登录信息准备

运行前需要准备以下信息（从银河证券营业部获取）：

1. **用户名** - 你的账号
2. **密码** - 账号密码
3. **服务器地址** - 格式：`ip:port`，例如：`192.168.1.100:8080`

## 🔧 手动测试代码

如果你想手动测试，可以使用以下代码：

```python
import amazingdata as ad

# 登录
result = ad.login(
    username='your_username',
    password='your_password', 
    server='server_ip:port'
)
print(f"登录结果: {result}")

# 测试查询（例如：获取股票信息）
try:
    # 查询平安银行的基本信息
    info = ad.get_security_info(code='000001.SZ')
    print(f"股票信息: {info}")
except Exception as e:
    print(f"查询失败: {e}")

# 登出
ad.logout()
print("已登出")
```

## 📖 常用API示例

根据开发手册，以下是一些常用的API：

### 1. 基础数据查询
```python
# 获取交易日历
calendar = ad.get_trading_calendar(
    start_date='20240101',
    end_date='20240131'
)

# 获取证券信息
security = ad.get_security_info(code='000001.SZ')

# 获取代码表
codes = ad.get_code_table()
```

### 2. 实时行情
```python
# 获取股票实时快照
snapshot = ad.get_stock_snapshot(code='000001.SZ')

# 获取实时K线
kline = ad.get_realtime_kline(
    code='000001.SZ',
    period='1m'  # 1分钟K线
)
```

### 3. 历史数据
```python
# 获取历史K线
history = ad.get_kline(
    code='000001.SZ',
    start_date='20240101',
    end_date='20240131',
    period='1d'  # 日K线
)

# 获取历史快照
snapshot_history = ad.get_snapshot_history(
    code='000001.SZ',
    date='20240115'
)
```

## 🚀 快速启动步骤

### 使用Docker（推荐）

1. **启动Docker**
   ```bash
   colima start
   # 或打开 Docker Desktop
   ```

2. **构建镜像**
   ```bash
   docker build -t amazingdata-sdk .
   ```

3. **运行登录测试**
   ```bash
   docker run -it --rm amazingdata-sdk python test_login.py
   ```

4. **或进入交互式环境**
   ```bash
   docker run -it --rm -v $(pwd):/app amazingdata-sdk bash
   # 然后在容器内运行
   python test_login.py
   ```

## ❓ 常见问题

### Q: 登录失败怎么办？
A: 检查以下几点：
- 账号密码是否正确
- 服务器地址格式是否正确（ip:port）
- 是否已向营业部申请开通权限
- 网络是否能连接到服务器

### Q: 没有登录信息怎么办？
A: 联系你的开户营业部申请开通AmazingData权限

### Q: Docker启动失败？
A: 
- 确保已安装Docker Desktop或Colima
- 运行 `colima start` 或打开Docker Desktop
- 检查Docker是否正常运行：`docker ps`

## 📞 获取帮助

- 查看开发手册：`AmazingData开发手册.pdf`
- 联系银河证券技术支持
- 咨询你的客户经理或营业部

---

**提示**：由于SDK不支持macOS，建议使用Docker方案进行开发和测试。

