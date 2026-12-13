output "url" {
  value = aws_sqs_queue.this.url
}
output "statements" {
  value = [{ Effect = "Allow", Action = ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"], Resource = [aws_sqs_queue.this.arn] }]
}
output "arn" {
  value = aws_sqs_queue.this.arn
}
