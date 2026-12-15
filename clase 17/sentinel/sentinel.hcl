policy "restrict-instance-type" {
  source            = "./restrict-instance-type.sentinel"
  enforcement_level = "hard-mandatory"
}

policy "block-public-s3" {
  source            = "./block-public-s3.sentinel"
  enforcement_level = "hard-mandatory"
}

policy "require-tags" {
  source            = "./require-tags.sentinel"
  enforcement_level = "soft-mandatory"
}

policy "limit-monthly-cost" {
  source            = "./limit-monthly-cost.sentinel"
  enforcement_level = "soft-mandatory"
}
