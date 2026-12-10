resource "aws_iam_user" "demo" {
  name = "backend-demo"
}
resource "aws_iam_user_group_membership" "backend" {
  user = aws_iam_user.demo.name
  groups = [
    aws_iam_group.teams["backend"].name
  ]
}