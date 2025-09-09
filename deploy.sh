#!/bin/bash

echo "=== Kafka Demo PoC 部署腳本 ==="

# 檢查是否安裝了kubectl
if ! command -v kubectl &> /dev/null; then
    echo "錯誤: kubectl 未安裝"
    exit 1
fi

# 檢查是否安裝了kind
if ! command -v kind &> /dev/null; then
    echo "錯誤: kind 未安裝，請先安裝 kind"
    echo "安裝指令: curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64"
    echo "chmod +x ./kind && sudo mv ./kind /usr/local/bin/"
    exit 1
fi

# 檢查是否安裝了Maven
if ! command -v mvn &> /dev/null; then
    echo "錯誤: Maven 未安裝"
    exit 1
fi

# 檢查是否安裝了Docker
if ! command -v docker &> /dev/null; then
    echo "錯誤: Docker 未安裝"
    exit 1
fi

# 編譯Java專案
echo "1. 編譯 Java 專案..."
mvn clean package -DskipTests

if [ $? -ne 0 ]; then
    echo "錯誤: Java 專案編譯失敗"
    exit 1
fi

# 建立Docker映像檔
echo "2. 建立 Docker 映像檔..."
docker build -t kafka-demo:latest .

if [ $? -ne 0 ]; then
    echo "錯誤: Docker 映像檔建立失敗"
    exit 1
fi

# 建立kind cluster
echo "3. 建立 kind cluster..."
kind create cluster --name kafka-demo

# 等待cluster就緒
echo "4. 等待 cluster 就緒..."
kubectl wait --for=condition=Ready nodes --all --timeout=300s

# 建立namespace
echo "5. 建立 namespace..."
kubectl create namespace kafka-demo
kubectl config set-context --current --namespace=kafka-demo

# 載入映像檔到kind
echo "6. 載入映像檔到 kind cluster..."
kind load docker-image kafka-demo:latest --name kafka-demo

# 部署Zookeeper
echo "7. 部署 Zookeeper..."
kubectl apply -f k8s/zookeeper-deployment.yaml

# 等待Zookeeper就緒
echo "8. 等待 Zookeeper 就緒..."
kubectl wait --for=condition=available deployment/zookeeper --timeout=300s

# 部署Kafka
echo "9. 部署 Kafka..."
kubectl apply -f k8s/kafka-deployment.yaml

# 等待Kafka就緒
echo "10. 等待 Kafka 就緒..."
kubectl wait --for=condition=available deployment/kafka --timeout=300s

# 等待Kafka完全啟動
echo "11. 等待 Kafka 完全啟動..."
sleep 30

# 部署Java應用
echo "12. 部署 Java 應用..."
kubectl apply -f k8s/java-app-deployment.yaml

# 等待應用就緒
echo "13. 等待應用就緒..."
kubectl wait --for=condition=available deployment/kafka-producer --timeout=300s
kubectl wait --for=condition=available deployment/kafka-consumer --timeout=300s

echo ""
echo "=== 部署完成 ==="
echo "查看所有pods: kubectl get pods"
echo "查看producer logs: kubectl logs -f deployment/kafka-producer"
echo "查看consumer logs: kubectl logs -f deployment/kafka-consumer"
echo "清理cluster: kind delete cluster --name kafka-demo"
