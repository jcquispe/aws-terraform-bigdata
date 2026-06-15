#!/bin/bash

echo "1. Desplegando infraestructura con Terraform..."
terraform apply -auto-approve

echo "2. Subiendo dataset de 10,000 registros al Data Lake en S3..."
aws s3 cp ventas_ecommerce.csv s3://bigdata-test-batch-2026/datos-crudos/

echo "3. Encendiendo el AWS Glue Crawler para catalogar la data..."
aws glue start-crawler --name crawler_ventas_tf

echo "Completado!"