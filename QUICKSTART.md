# AmazingData SDK 快速开始

## 虚拟环境使用指南

### 激活虚拟环境

**方式1: 使用快捷脚本**
```bash
source activate_env.sh
```

**方式2: 手动激活**
```bash
source venv/bin/activate
```

### 验证环境
激活后，你应该看到命令行前面有 `(venv)` 标识：
```bash
(venv) ➜ amazingData
```

### 安装SDK

当你获取到wheel文件后：
```bash
# 确保虚拟环境已激活
pip install --upgrade pip

# 安装SDK
pip install tgw-1.7.1-py3-none-any.whl
pip install AmazingData-1.0.24-cp313-none-any.whl  # Python 3.13版本
```

### 运行测试
```bash
python test_amazingdata.py
```

### 退出虚拟环境
```bash
deactivate
```

## 项目结构

```
amazingData/
├── venv/                       # 虚拟环境目录
├── AmazingData开发手册.pdf      # 官方文档
├── README.md                   # 详细说明文档
├── test_amazingdata.py        # 测试脚本
├── activate_env.sh            # 快捷激活脚本
├── .gitignore                 # Git忽略文件
└── QUICKSTART.md              # 本文件
```

## 常用命令

```bash
# 查看已安装的包
pip list

# 导出依赖
pip freeze > requirements.txt

# 安装依赖（如果有requirements.txt）
pip install -r requirements.txt

# 升级pip
pip install --upgrade pip
```

## 下一步

1. ✅ 虚拟环境已创建
2. ⬜ 获取SDK的wheel文件（联系银河证券）
3. ⬜ 激活虚拟环境并安装SDK
4. ⬜ 运行测试脚本验证
5. ⬜ 开始开发你的量化策略

## 需要帮助？

查看 `README.md` 获取更详细的信息。

