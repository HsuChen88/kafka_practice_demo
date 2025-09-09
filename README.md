# Kafka 核心概念與架構 PoC

這是一個展示Apache Kafka核心概念與架構的Proof of Concept (PoC)專案，使用Java、Kubernetes和Docker技術棧。

## 專案概述

本專案展示以下Kafka核心概念：

- **Producer**: 訊息生產者，負責發送訊息到Kafka topic
- **Consumer**: 訊息消費者，從Kafka topic接收並處理訊息
- **Topic**: 訊息的分類容器
- **Partition**: Topic的分區，提供並行處理能力
- **Offset**: 訊息在partition中的位置標識
- **Consumer Group**: 消費者群組，實現負載均衡

## 技術棧

- **Java 11**: 主要開發語言
- **Apache Kafka 3.6.0**: 訊息佇列系統
- **Kubernetes**: 容器編排平台
- **Docker**: 容器化技術
- **Kind**: 本地Kubernetes集群
- **Maven**: 專案建構工具

## 專案結構

```
kakfa_demo/
├── src/main/java/com/example/kafka/
│   ├── ProducerDemo.java      # Kafka Producer示範
│   └── ConsumerDemo.java      # Kafka Consumer示範
├── src/main/resources/
│   └── logback.xml            # 日誌配置
├── k8s/
│   ├── kafka-deployment.yaml  # Kafka部署配置
│   ├── zookeeper-deployment.yaml # Zookeeper部署配置
│   └── java-app-deployment.yaml  # Java應用部署配置
├── pom.xml                    # Maven配置
├── Dockerfile                 # Docker映像檔配置
├── deploy.sh                  # 部署腳本
└── README.md                  # 專案說明
```

## 快速開始

### 前置需求

1. **Java 11+**
2. **Maven 3.6+**
3. **Docker**
4. **Kubectl**
5. **Kind** (Kubernetes in Docker)

### 安裝Kind

```bash
# 下載並安裝kind
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/

# 驗證安裝
kind version
```

### 部署步驟

1. **執行部署腳本**
   ```bash
   ./deploy.sh
   ```

2. **查看部署狀態**
   ```bash
   kubectl get pods
   kubectl get services
   ```

3. **查看應用日誌**
   ```bash
   # 查看Producer日誌
   kubectl logs -f deployment/kafka-producer
   
   # 查看Consumer日誌
   kubectl logs -f deployment/kafka-consumer
   ```

4. **清理環境**
   ```bash
   kind delete cluster --name kafka-demo
   ```

## 功能說明

### Producer功能

- 發送同步訊息到Kafka topic
- 發送異步訊息並處理回調
- 使用JSON格式的結構化訊息
- 包含溫度、濕度等感測器數據模擬
- 支援訊息重試和冪等性

### Consumer功能

- 從Kafka topic消費訊息
- 支援手動offset提交
- 解析JSON格式訊息
- 顯示詳細的訊息元數據
- 支援消費者群組功能

### Kafka配置

- **Topic**: `demo-topic`
- **Partitions**: 3個分區
- **Replication Factor**: 1
- **Consumer Group**: `demo-consumer-group`
- **Auto Topic Creation**: 啟用

## 核心概念展示

### 1. 訊息生產與消費

Producer發送訊息到topic，Consumer從topic消費訊息，展示基本的pub-sub模式。

### 2. 分區與並行處理

Topic被分為3個partition，支援並行處理，提高吞吐量。

### 3. 消費者群組

多個Consumer可以組成群組，實現負載均衡和容錯。

### 4. Offset管理

Consumer使用offset追蹤已處理的訊息位置，支援斷點續傳。

### 5. 訊息可靠性

- ACK配置確保訊息持久化
- 重試機制處理網路異常
- 冪等性防止重複訊息

## 監控與除錯

### 查看Kafka狀態

```bash
# 進入Kafka pod
kubectl exec -it deployment/kafka -- bash

# 列出topics
kafka-topics --bootstrap-server localhost:9092 --list

# 查看topic詳情
kafka-topics --bootstrap-server localhost:9092 --describe --topic demo-topic

# 查看consumer groups
kafka-consumer-groups --bootstrap-server localhost:9092 --list
```

### 手動測試

```bash
# 進入Kafka pod
kubectl exec -it deployment/kafka -- bash

# 發送測試訊息
kafka-console-producer --bootstrap-server localhost:9092 --topic demo-topic

# 消費測試訊息
kafka-console-consumer --bootstrap-server localhost:9092 --topic demo-topic --from-beginning
```

## 故障排除

### 常見問題

1. **Pod無法啟動**
   - 檢查資源限制
   - 查看pod日誌: `kubectl logs <pod-name>`

2. **無法連接到Kafka**
   - 確認Kafka服務正常運行
   - 檢查網路配置

3. **訊息無法消費**
   - 確認Consumer Group配置
   - 檢查offset設定

### 日誌查看

```bash
# 查看所有pods
kubectl get pods

# 查看特定pod日誌
kubectl logs <pod-name>

# 即時查看日誌
kubectl logs -f <pod-name>
```

## 擴展功能

### 可選改進

1. **多個Consumer實例**: 展示負載均衡
2. **不同Topic**: 展示多topic處理
3. **訊息序列化**: 使用Avro或Protobuf
4. **監控儀表板**: 整合Prometheus和Grafana
5. **安全配置**: 啟用SASL/SSL認證

## 學習資源

- [Apache Kafka官方文檔](https://kafka.apache.org/documentation/)
- [Kubernetes官方文檔](https://kubernetes.io/docs/)
- [Docker官方文檔](https://docs.docker.com/)

