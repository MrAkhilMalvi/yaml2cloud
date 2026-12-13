output "statements" {
  value = [{ Effect = "Allow", Action = ["sns:Publish"], Resource = [aws_sns_topic.this.arn] }]
}
