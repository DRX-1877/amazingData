# AmazingData SDK 官方下载指南

## 📥 官方下载地址

**云盘地址：**
```
https://cloud.chinastock.com.cn/p/DSG36jYQx2IY_Y8CIAA
```

**下载路径：**
进入云盘后，找到：`"业务介绍" → "安装包下载"`

## 📦 需要下载的文件

根据你的Python版本（3.13），需要下载：

1. `tgw-1.7.1-py3-none-any.whl`
2. `AmazingData-1.0.24-cp313-none-any.whl` (Python 3.13版本)

如果没有cp313版本，可以尝试其他版本：
- `AmazingData-1.0.24-cp312-none-any.whl` (Python 3.12)
- `AmazingData-1.0.24-cp311-none-any.whl` (Python 3.11)
- `AmazingData-1.0.24-cp310-none-any.whl` (Python 3.10)

## 🔑 权限申请

**重要提示：** SDK需要账号、密码、IP和端口号才能使用

**申请方式：**
联系**您的开户营业部**申请开通权限

**需要获取的信息：**
- 用户名 (username)
- 密码 (password)
- 服务器地址 (server IP)
- 端口号 (port)

## 📞 联系方式

**官方网站：**
- 中国银河证券：https://www.chinastock.com.cn

**建议联系：**
1. 你的开户营业部
2. 银河证券客服热线
3. 银河证券技术支持部门

## 🚀 下载后的安装步骤

### 1. 将下载的wheel文件放到项目目录
```bash
cd /Users/rd1988/code/02-my-projects/amazingData
# 将下载的 .whl 文件复制到这里
```

### 2. 激活虚拟环境
```bash
source venv/bin/activate
```

### 3. 安装SDK
```bash
pip install tgw-1.7.1-py3-none-any.whl
pip install AmazingData-1.0.24-cp313-none-any.whl
```

### 4. 运行测试
```bash
python test_amazingdata.py
```

### 5. 测试连接（需要权限）
```python
import AmazingData

# 使用申请到的账号信息
result = AmazingData.login(
    username='your_username',      # 从营业部获取
    password='your_password',      # 从营业部获取
    server='server_ip:port'        # 从营业部获取
)
print(result)
```

## ⚠️ 注意事项

1. **需要开户**：必须是银河证券的客户
2. **需要申请权限**：不是所有客户都能使用，需要向营业部申请
3. **可能有费用**：数据服务可能需要付费，具体咨询营业部
4. **合规使用**：仅用于个人投资研究，不得用于非法用途

## 🔍 如果云盘链接无法访问

可能的原因：
- 链接已过期
- 需要登录银河证券账号
- 需要特定权限才能访问

**解决方案：**
1. 联系银河证券客服获取最新下载链接
2. 登录银河证券官网查找相关资源
3. 咨询你的客户经理或营业部

## 📋 检查清单

- [ ] 访问官方云盘下载SDK
- [ ] 下载对应Python版本的wheel文件
- [ ] 联系营业部申请使用权限
- [ ] 获取账号、密码、服务器信息
- [ ] 安装SDK到虚拟环境
- [ ] 运行测试脚本验证
- [ ] 测试实际连接和数据获取

---

**更新时间：** 2026-02-24  
**SDK版本：** tgw 1.7.1 / AmazingData 1.0.24

