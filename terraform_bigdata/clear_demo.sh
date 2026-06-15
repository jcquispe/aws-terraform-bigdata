#!/bin/bash

echo "1. Deteniendo el AWS Glue Crawler si está ejecutándose..."

aws glue stop-crawler --name crawler_ventas_tf 2>/dev/null

echo "2. Vaciando los archivos del Bucket en S3 de forma forzada..."
aws s3 rm s3://bigdata-test-batch-2026 --recursive

echo "3. Destruyendo la infraestructura con Terraform..."
terraform destroy -auto-approve

echo "Entorno limpio!"