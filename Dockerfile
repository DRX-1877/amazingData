FROM python:3.12-slim

WORKDIR /app

# 配置pip使用国内镜像
RUN pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/

# 复制wheel文件
COPY tgw-1.0.8.5-py3-none-any.whl .
COPY AmazingData-1.0.28-cp312-none-any.whl .

# 安装SDK（与 cp312 版本匹配）
RUN pip install --no-cache-dir tgw-1.0.8.5-py3-none-any.whl && \
    pip install --no-cache-dir AmazingData-1.0.28-cp312-none-any.whl

# 复制测试脚本
COPY test_amazingdata.py .
COPY test_login.py .
COPY test_login_auto.py .
COPY test_login_simple.py .
COPY test_get_code_list_simple.py .

# 默认运行最简单的登录测试脚本
CMD ["python", "test_login_simple.py"]

