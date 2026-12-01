import json


def lambda_handler(event, context):
    for record in event["Records"]:
        pedido = json.loads(record["body"])

        print(json.dumps({
            "mensaje": "Pedido procesado correctamente",
            "pedido": pedido,
            "messageId": record["messageId"]
        }, ensure_ascii=False))

    return {"procesado": True}
    