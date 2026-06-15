#!/bin/bash

echo "1. Deteniendo el AWS Glue Crawler de Streaming por seguridad..."
aws glue stop-crawler --name crawler_streaming_tf 2>/dev/null

echo "2. Vaciando los archivos JSON del Data Lake en S3..."
aws s3 rm s3://demo-bigdata-streaming-2026 --recursive

echo "3. Destruyendo la infraestructura de Streaming con Terraform..."
terraform destroy -auto-approve

echo "Entorno limpio!"