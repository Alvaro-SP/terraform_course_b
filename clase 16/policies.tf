
data "aws_iam_policy_document" "backend" {
  statement {
    sid    = "ReadEC2"
    effect = "Allow"
    actions = [
      "ec2:DescribeInstances"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "backend" {
  name   = "backend-policy"
  policy = data.aws_iam_policy_document.backend.json
}

resource "aws_iam_group_policy_attachment" "backend" {
  group      = aws_iam_group.teams["backend"].name
  policy_arn = aws_iam_policy.backend.arn
}