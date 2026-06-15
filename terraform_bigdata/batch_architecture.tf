provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "data_lake_batch" {
  bucket        = "bigdata-test-batch-2026"
  force_destroy = true
}

resource "aws_s3_object" "folder_datos_crudos" {
  bucket = aws_s3_bucket.data_lake_batch.id
  key    = "datos-crudos/"
}

resource "aws_s3_object" "folder_resultados_athena" {
  bucket = aws_s3_bucket.data_lake_batch.id
  key    = "resultados-athena/"
}

resource "aws_glue_catalog_database" "db_ecommerce_batch" {
  name = "db_ecommerce_batch_tf"
}

resource "aws_iam_role" "glue_crawler_role" {
  name = "RolGlueCrawlerTerraform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service_attach" {
  role       = aws_iam_role.glue_crawler_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy" "glue_s3_read_policy" {
  name = "PermisosGlueS3Terraform"
  role = aws_iam_role.glue_crawler_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.data_lake_batch.arn,
          "${aws_s3_bucket.data_lake_batch.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_glue_crawler" "ventas_crawler" {
  database_name = aws_glue_catalog_database.db_ecommerce_batch.name
  name          = "crawler_ventas_tf"
  role          = aws_iam_role.glue_crawler_role.arn

  s3_target {
    path = "s3://${aws_s3_bucket.data_lake_batch.bucket}/datos-crudos/"
  }
}

resource "aws_athena_workgroup" "athena_demo_wg" {
  name = "workgroup_exposicion_tf"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = false

    result_configuration {
      output_location = "s3://${aws_s3_bucket.data_lake_batch.bucket}/resultados-athena/"
    }
  }
}