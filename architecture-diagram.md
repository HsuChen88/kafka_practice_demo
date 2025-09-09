# Kafka Demo PoC 架構圖

## 系統架構

```mermaid
graph TB
    subgraph "Kubernetes Cluster (kind)"
        subgraph "Zookeeper"
            ZK[Zookeeper Pod]
        end
        
        subgraph "Kafka"
            K[Kafka Pod]
            KS[Kafka Service]
        end
        
        subgraph "Java Applications"
            P[Producer Pod]
            C[Consumer Pod]
        end
        
        subgraph "Topics"
            T1[Partition 0]
            T2[Partition 1] 
            T3[Partition 2]
        end
    end
    
    ZK --> K
    K --> T1
    K --> T2
    K --> T3
    P --> KS
    KS --> C
    T1 --> C
    T2 --> C
    T3 --> C
```

## 資料流程

```mermaid
sequenceDiagram
    participant P as Producer
    participant K as Kafka
    participant T as Topic
    participant C as Consumer
    
    P->>K: 發送訊息
    K->>T: 儲存到Partition
    K-->>P: ACK確認
    
    C->>K: 訂閱Topic
    K->>C: 推送訊息
    C->>K: 提交Offset
```

## 核心概念

### 1. Producer
- 發送JSON格式訊息
- 支援同步/異步發送
- 包含重試和冪等性機制

### 2. Consumer
- 從Topic消費訊息
- 支援Consumer Group
- 手動Offset管理

### 3. Topic & Partitions
- 3個分區提供並行處理
- 支援負載均衡
- 訊息持久化儲存

### 4. Zookeeper
- 管理Kafka叢集元數據
- 協調服務發現
- 維護配置資訊
