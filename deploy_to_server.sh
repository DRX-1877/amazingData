#!/bin/bash
# 部署AmazingData SDK到Ubuntu服务器

echo "🚀 部署AmazingData SDK到Ubuntu服务器"
echo "=========================================="
echo ""

# 1. 上传文件
echo "📦 上传SDK文件..."
scp tgw-1.0.8.5-py3-none-any.whl itsok:/tmp/
scp AmazingData-1.0.28-cp312-none-any.whl itsok:/tmp/
scp test_amazingdata.py itsok:/tmp/
scp test_login.py itsok:/tmp/

echo ""
echo "✅ 文件上传完成"
echo ""

# 2. 在服务器上安装
echo "🔧 在服务器上安装SDK..."
ssh itsok << 'ENDSSH'
set -e

echo "检查Python版本..."
python3 --version

echo ""
echo "安装pip（如果需要）..."
sudo apt-get update -qq
sudo apt-get install -y python3-pip

echo ""
echo "创建工作目录..."
mkdir -p ~/amazingdata
cd ~/amazingdata

echo ""
echo "复制文件..."
cp /tmp/*.whl .
cp /tmp/test_*.py .

echo ""
echo "安装tgw..."
pip3 install tgw-1.0.8.5-py3-none-any.whl

echo ""
echo "安装AmazingData..."
pip3 install AmazingData-1.0.28-cp312-none-any.whl

echo ""
echo "=========================================="
echo "✅ SDK安装完成！"
echo "=========================================="
echo ""

echo "运行兼容性测试..."
python3 test_amazingdata.py

ENDSSH

echo ""
echo "=========================================="
echo "🎉 部署完成！"
echo "=========================================="
echo ""
echo "📝 如何使用："
echo ""
echo "1. 连接到服务器："
echo "   ssh itsok"
echo ""
echo "2. 进入工作目录："
echo "   cd ~/amazingdata"
echo ""
echo "3. 运行登录测试："
echo "   python3 test_login.py"
echo ""
echo "4. 或者直接从Mac运行："
echo "   ssh itsok 'cd ~/amazingdata && python3 test_login.py'"
echo ""
