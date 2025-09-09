FROM openjdk:11-jre-slim

# 安裝必要的工具
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 設定工作目錄
WORKDIR /app

# 複製JAR檔案
COPY target/kafka-demo-1.0.0.jar app.jar

# 建立啟動腳本
RUN echo '#!/bin/bash\n\
if [ "$1" = "producer" ]; then\n\
    java -cp app.jar com.example.kafka.ProducerDemo\n\
elif [ "$1" = "consumer" ]; then\n\
    java -cp app.jar com.example.kafka.ConsumerDemo\n\
else\n\
    echo "Usage: $0 {producer|consumer}"\n\
    exit 1\n\
fi' > /app/start.sh && chmod +x /app/start.sh

# 預設命令
CMD ["/app/start.sh", "producer"]
