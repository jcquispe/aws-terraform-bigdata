import json
import time
import random
from datetime import datetime
import boto3

NOMBRE_STREAM = 'stream_ventas_ecommerce'
REGION_AWS = 'us-east-1' 

kinesis_client = boto3.client('kinesis', region_name=REGION_AWS)

opciones_categorias = ['Electrónica', 'Ropa', 'Hogar']
pesos_categorias = [0.70, 0.15, 0.15]

categorias_productos = {
    'Electrónica': ['Smartphone', 'Laptop', 'Audífonos Bluetooth'],
    'Ropa': ['Camiseta', 'Jeans', 'Zapatillas'],
    'Hogar': ['Lámpara LED', 'Cafetera', 'Aspiradora Robot']
}
opciones_pagos = ['Tarjeta de Crédito', 'PayPal', 'Apple Pay', 'Google Pay']
pesos_pagos = [0.45, 0.12, 0.25, 0.18]

opciones_paises = ['Costa Rica', 'Colombia', 'Panamá', 'Honduras', 'Nicaragua', 'Islas Virgenes', 'Aruba', 'Jamaica']
pesos_paises = [0.35, 0.08, 0.10, 0.12, 0.17, 0.05, 0.03, 0.1]
print("Iniciando Productor de Big Data en Tiempo Real...")
print("Presiona Ctrl+C para detener la simulación.\n")

id_contador = 200000

while True:
    try:
        categoria = random.choices(opciones_categorias, weights=pesos_categorias)[0]
        producto = random.choice(categorias_productos[categoria])
    
        precio = round(random.uniform(300, 1000), 2) if categoria == 'Electrónica' else round(random.uniform(15, 150), 2)
        
        metodo_pago = random.choices(opciones_pagos, weights=pesos_pagos)[0]
        pais = random.choices(opciones_paises, weights=pesos_paises)[0]
        
        datos_transaccion = {
            'id_transaccion': f"TRX-{id_contador}",
            'fecha': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'id_usuario': f"USR-{random.randint(5001, 9999)}",
            'producto': producto,
            'categoria': categoria,
            'precio': precio,
            'descuento_aplicado': random.choice([0, 0, 0.10]),
            'metodo_pago': metodo_pago,
            'pais': pais
        }
        
        payload = json.dumps(datos_transaccion)
        
        kinesis_client.put_record(
            StreamName=NOMBRE_STREAM,
            Data=payload,
            PartitionKey=datos_transaccion['id_usuario']
        )
        
        print(f"[LIVE] {pais} | {categoria} | {metodo_pago} | ${precio} USD")
        id_contador += 1
        time.sleep(random.uniform(0.2, 0.8))
        
    except KeyboardInterrupt:
        print("\nSimulación detenida por el usuario.")
        break
    except Exception as e:
        print(f"\nError al enviar datos a AWS: {e}")
        time.sleep(2)