

resource "aws_iam_group" "teams" {
  for_each = toset([
    "backend",
    "frontend",
    "data"
  ])
  name = each.key
}