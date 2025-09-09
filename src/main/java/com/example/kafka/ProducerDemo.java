package com.example.kafka;

import org.apache.kafka.clients.producer.*;
import org.apache.kafka.common.serialization.StringSerializer;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Properties;
import java.util.Random;
import java.util.concurrent.ExecutionException;

/**
 * Kafka Producer 示範程式
 * 展示如何發送訊息到Kafka topic
 */
public class ProducerDemo {
    
    private static final String BOOTSTRAP_SERVERS = "kafka-service:9092";
    private static final String TOPIC_NAME = "demo-topic";
    private static final ObjectMapper objectMapper = new ObjectMapper();
    private static final Random random = new Random();
    
    public static void main(String[] args) {
        System.out.println("=== Kafka Producer Demo 開始 ===");
        
        // 建立Producer配置
        Properties props = new Properties();
        props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, BOOTSTRAP_SERVERS);
        props.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
        props.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class.getName());
        
        // 設定可靠性配置
        props.put(ProducerConfig.ACKS_CONFIG, "all");
        props.put(ProducerConfig.RETRIES_CONFIG, 3);
        props.put(ProducerConfig.ENABLE_IDEMPOTENCE_CONFIG, true);
        
        // 建立Producer
        KafkaProducer<String, String> producer = new KafkaProducer<>(props);
        
        try {
            // 發送多筆訊息
            for (int i = 1; i <= 10; i++) {
                String message = createMessage(i);
                String key = "message-" + i;
                
                // 建立ProducerRecord
                ProducerRecord<String, String> record = new ProducerRecord<>(TOPIC_NAME, key, message);
                
                // 發送訊息（同步）
                RecordMetadata metadata = producer.send(record).get();
                
                System.out.printf("訊息 %d 已發送 - Topic: %s, Partition: %d, Offset: %d%n",
                    i, metadata.topic(), metadata.partition(), metadata.offset());
                
                // 間隔1秒
                Thread.sleep(1000);
            }
            
            // 發送異步訊息
            System.out.println("\n--- 發送異步訊息 ---");
            for (int i = 11; i <= 15; i++) {
                String message = createMessage(i);
                String key = "async-message-" + i;
                
                ProducerRecord<String, String> record = new ProducerRecord<>(TOPIC_NAME, key, message);
                
                // 異步發送
                producer.send(record, new Callback() {
                    @Override
                    public void onCompletion(RecordMetadata metadata, Exception exception) {
                        if (exception == null) {
                            System.out.printf("異步訊息已發送 - Topic: %s, Partition: %d, Offset: %d%n",
                                metadata.topic(), metadata.partition(), metadata.offset());
                        } else {
                            System.err.println("發送失敗: " + exception.getMessage());
                        }
                    }
                });
                
                Thread.sleep(500);
            }
            
        } catch (InterruptedException | ExecutionException e) {
            System.err.println("發送訊息時發生錯誤: " + e.getMessage());
        } finally {
            producer.close();
            System.out.println("\n=== Kafka Producer Demo 結束 ===");
        }
    }
    
    /**
     * 建立範例訊息
     */
    private static String createMessage(int messageId) {
        ObjectNode message = objectMapper.createObjectNode();
        message.put("id", messageId);
        message.put("timestamp", LocalDateTime.now().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
        message.put("content", "這是第 " + messageId + " 筆訊息");
        message.put("temperature", random.nextDouble() * 30 + 10); // 10-40度
        message.put("humidity", random.nextDouble() * 100); // 0-100%
        
        return message.toString();
    }
}
