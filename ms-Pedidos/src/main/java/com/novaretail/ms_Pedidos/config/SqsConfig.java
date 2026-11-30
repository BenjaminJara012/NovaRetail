package com.novaretail.ms_Pedidos.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sqs.SqsClient;

@Configuration
public class SqsConfig {

    @Bean
    @ConditionalOnProperty(
        name = "aws.sqs.enabled",
        havingValue = "true"
    )
    public SqsClient sqsClient(
            @Value("${aws.region}") String region) {

        return SqsClient.builder()
                .region(Region.of(region))
                .build();
    }
}
