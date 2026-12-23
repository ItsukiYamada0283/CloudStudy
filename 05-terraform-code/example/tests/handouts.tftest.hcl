mock_provider "aws" {}

run "handouts_defaults" {
  command = plan

  assert {
    condition     = aws_s3_bucket.handouts.tags["Environment"] == "dev" && !aws_s3_bucket.handouts.force_destroy
    error_message = "既定の環境は dev とし、強制削除を無効にします。"
  }

  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.handouts.block_public_acls,
      aws_s3_bucket_public_access_block.handouts.ignore_public_acls,
      aws_s3_bucket_public_access_block.handouts.block_public_policy,
      aws_s3_bucket_public_access_block.handouts.restrict_public_buckets,
    ])
    error_message = "パブリックアクセスのブロックは4項目すべて有効にします。"
  }

  assert {
    condition     = aws_s3_bucket_versioning.handouts.versioning_configuration[0].status == "Enabled"
    error_message = "資料の版を残します。"
  }
}

run "production_tag" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = aws_s3_bucket.handouts.tags["Environment"] == "prod"
    error_message = "指定した環境をタグに反映します。"
  }
}

run "reject_unknown_environment" {
  command = plan

  variables {
    environment = "production"
  }

  expect_failures = [var.environment]
}
