package com.example.kafka;

import org.apache.kafka.clients.consumer.*;
import org.apache.kafka.common.serialization.StringDeserializer;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.time.Duration;
import java.util.Arrays;
import java.util.Properties;

/**
 * Kafka Consumer 示範程式
 * 展示如何從Kafka topic消費訊息
 */
public class ConsumerDemo {
    
    private static final String BOOTSTRAP_SERVERS = "kafka-service:9092";
    private static final String TOPIC_NAME = "demo-topic";
    private static final String GROUP_ID = "demo-consumer-group";
    private static final ObjectMapper objectMapper = new ObjectMapper();
    
    public static void main(String[] args) {
        System.out.println("=== Kafka Consumer Demo 開始 ===");
        
        // 建立Consumer配置
        Properties props = new Properties();
        props.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, BOOTSTRAP_SERVERS);
        props.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class.getName());
        props.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class.getName());
        props.put(ConsumerConfig.GROUP_ID_CONFIG, GROUP_ID);
        props.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        
        // 手動提交offset配置
        props.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);
        
        // 建立Consumer
        KafkaConsumer<String, String> consumer = new KafkaConsumer<>(props);
        
        try {
            // 訂閱topic
            consumer.subscribe(Arrays.asList(TOPIC_NAME));
            System.out.println("已訂閱 topic: " + TOPIC_NAME);
            System.out.println("等待訊息...\n");
            
            int messageCount = 0;
            
            while (true) {
                // 輪詢訊息
                ConsumerRecords<String, String> records = consumer.poll(Duration.ofMillis(1000));
                
                if (records.isEmpty()) {
                    System.out.println("沒有新訊息，繼續等待...");
                    continue;
                }
                
                // 處理每筆訊息
                for (ConsumerRecord<String, String> record : records) {
                    messageCount++;
                    processMessage(record, messageCount);
                }
                
                // 手動提交offset
                consumer.commitSync();
                System.out.println("已提交 offset\n");
                
                // 如果收到足夠的訊息就停止（用於示範）
                if (messageCount >= 20) {
                    System.out.println("已收到足夠的訊息，停止消費");
                    break;
                }
            }
            
        } catch (Exception e) {
            System.err.println("消費訊息時發生錯誤: " + e.getMessage());
        } finally {
            consumer.close();
            System.out.println("=== Kafka Consumer Demo 結束 ===");
        }
    }
    
    /**
     * 處理單筆訊息
     */
    private static void processMessage(ConsumerRecord<String, String> record, int messageCount) {
        try {
            // 解析JSON訊息
            JsonNode message = objectMapper.readTree(record.value());
            
            System.out.println("=== 訊息 #" + messageCount + " ===");
            System.out.println("Key: " + record.key());
            System.out.println("Topic: " + record.topic());
            System.out.println("Partition: " + record.partition());
            System.out.println("Offset: " + record.offset());
            System.out.println("Timestamp: " + record.timestamp());
            System.out.println("內容:");
            System.out.println("  ID: " + message.get("id").asText());
            System.out.println("  時間: " + message.get("timestamp").asText());
            System.out.println("  內容: " + message.get("content").asText());
            System.out.println("  溫度: " + String.format("%.2f°C", message.get("temperature").asDouble()));
            System.out.println("  濕度: " + String.format("%.2f%%", message.get("humidity").asDouble()));
            System.out.println();
            
        } catch (Exception e) {
            System.err.println("處理訊息時發生錯誤: " + e.getMessage());
            System.out.println("原始訊息: " + record.value());
        }
    }
}
