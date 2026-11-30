package com.novaretail.ms_Pedidos.service;

import com.novaretail.ms_Pedidos.model.PedidoModel;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import software.amazon.awssdk.services.sqs.SqsClient;

@Service
public class SqsPublisherService {

    private static final Logger log =
            LoggerFactory.getLogger(SqsPublisherService.class);

    private final ObjectProvider<SqsClient> sqsClientProvider;
    private final String queueUrl;

    public SqsPublisherService(
            ObjectProvider<SqsClient> sqsClientProvider,
            @Value("${aws.sqs.queue-url}") String queueUrl) {

        this.sqsClientProvider = sqsClientProvider;
        this.queueUrl = queueUrl;
    }

    public void publicarPedido(PedidoModel pedido) {

        SqsClient sqsClient = sqsClientProvider.getIfAvailable();

        if (sqsClient == null) {
            log.info("SQS desactivado. Pedido: {}", pedido.getId());
            return;
        }

        String mensaje = String.format(
                "{\"evento\":\"PEDIDO_CREADO\","
                + "\"pedidoId\":%d,"
                + "\"usuarioId\":%d,"
                + "\"total\":%s,"
                + "\"estado\":\"PENDIENTE\"}",
                pedido.getId(),
                pedido.getUsuarioId(),
                pedido.getTotal().toPlainString()
        );

        var respuesta = sqsClient.sendMessage(request -> request
                .queueUrl(queueUrl)
                .messageBody(mensaje));

        log.info("Pedido enviado a SQS. MessageId: {}",
                respuesta.messageId());
    }
}
