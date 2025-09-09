#!/bin/bash

echo "=== 安裝 Kafka Demo PoC 前置需求 ==="

# 檢查作業系統
if [[ "$OSTYPE" != "linux-gnu"* ]]; then
    echo "此腳本僅支援 Linux 系統"
    exit 1
fi

# 更新套件列表
echo "1. 更新套件列表..."
sudo apt-get update

# 安裝Java 11
echo "2. 安裝 Java 11..."
if ! command -v java &> /dev/null; then
    sudo apt-get install -y openjdk-11-jdk
    echo "Java 11 已安裝"
else
    echo "Java 已安裝: $(java -version 2>&1 | head -n 1)"
fi

# 安裝Maven
echo "3. 安裝 Maven..."
if ! command -v mvn &> /dev/null; then
    sudo apt-get install -y maven
    echo "Maven 已安裝"
else
    echo "Maven 已安裝: $(mvn -version | head -n 1)"
fi

# 安裝Docker
echo "4. 安裝 Docker..."
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    echo "Docker 已安裝，請重新登入以使用Docker"
else
    echo "Docker 已安裝: $(docker --version)"
fi

# 安裝kubectl
echo "5. 安裝 kubectl..."
if ! command -v kubectl &> /dev/null; then
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
    rm kubectl
    echo "kubectl 已安裝"
else
    echo "kubectl 已安裝: $(kubectl version --client --short 2>/dev/null || kubectl version --client)"
fi

# 安裝kind
echo "6. 安裝 kind..."
if ! command -v kind &> /dev/null; then
    curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
    chmod +x ./kind
    sudo mv ./kind /usr/local/bin/
    echo "kind 已安裝"
else
    echo "kind 已安裝: $(kind version)"
fi

echo ""
echo "=== 安裝完成 ==="
echo "請重新登入或執行 'newgrp docker' 以使用Docker"
echo "然後執行 './deploy.sh' 開始部署"
