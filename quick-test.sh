#!/bin/bash

echo "=== Kafka Demo 快速測試 ==="

# 檢查必要工具
echo "1. 檢查必要工具..."
for tool in java mvn docker kubectl kind; do
    if command -v $tool &> /dev/null; then
        echo "✓ $tool 已安裝"
    else
        echo "✗ $tool 未安裝"
        exit 1
    fi
done

# 編譯專案
echo "2. 編譯 Java 專案..."
mvn clean compile

if [ $? -eq 0 ]; then
    echo "✓ 編譯成功"
else
    echo "✗ 編譯失敗"
    exit 1
fi

# 建立Docker映像檔
echo "3. 建立 Docker 映像檔..."
mvn package -DskipTests
docker build -t kafka-demo:latest .

if [ $? -eq 0 ]; then
    echo "✓ Docker 映像檔建立成功"
else
    echo "✗ Docker 映像檔建立失敗"
    exit 1
fi

# 檢查Kubernetes cluster
echo "4. 檢查 Kubernetes cluster..."
if kind get clusters | grep -q kafka-demo; then
    echo "✓ kind cluster 'kafka-demo' 存在"
else
    echo "! kind cluster 'kafka-demo' 不存在，請先執行 ./deploy.sh"
    exit 1
fi

# 檢查pods狀態
echo "5. 檢查 pods 狀態..."
kubectl get pods

echo ""
echo "=== 快速測試完成 ==="
echo "執行以下命令查看日誌："
echo "  kubectl logs -f deployment/kafka-producer"
echo "  kubectl logs -f deployment/kafka-consumer"
