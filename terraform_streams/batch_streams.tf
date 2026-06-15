provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "data_lake_streaming" {
  bucket        = "demo-bigdata-streaming-2026"
  force_destroy = true
}

resource "aws_glue_catalog_database" "db_streaming" {
  name = "db_ecommerce_streaming"
}

resource "aws_kinesis_stream" "stream_ventas" {
  name             = "stream_ventas_ecommerce"
  shard_count      = 1
  retention_period = 24

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }
}

resource "aws_iam_role" "firehose_role" {
  name = "RolFirehoseStreamingTerraform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "firehose.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "firehose_policy" {
  name = "PermisosFirehoseStreaming"
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:AbortMultipartUpload",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:PutObject"
        ]
        Resource = [
          aws_s3_bucket.data_lake_streaming.arn,
          "${aws_s3_bucket.data_lake_streaming.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListShards"
        ]
        Resource = aws_kinesis_stream.stream_ventas.arn
      }
    ]
  })
}

resource "aws_kinesis_firehose_delivery_stream" "firehose_stream" {
  name        = "firehose_a_s3_streaming"
  destination = "extended_s3"

  kinesis_source_configuration {
    kinesis_stream_arn = aws_kinesis_stream.stream_ventas.arn
    role_arn           = aws_iam_role.firehose_role.arn
  }

  extended_s3_configuration {
    role_arn   = aws_iam_role.firehose_role.arn
    bucket_arn = aws_s3_bucket.data_lake_streaming.arn
    prefix     = "datos-streaming/"
  }
}

resource "aws_iam_role" "glue_streaming_role" {
  name = "RolGlueStreamingTerraform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "glue.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "glue_streaming_attach" {
  role       = aws_iam_role.glue_streaming_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_glue_crawler" "streaming_crawler" {
  database_name = aws_glue_catalog_database.db_streaming.name
  name          = "crawler_streaming_tf"
  role          = aws_iam_role.glue_streaming_role.arn

  s3_target {
    path = "s3://${aws_s3_bucket.data_lake_streaming.bucket}/datos-streaming/"
  }
}