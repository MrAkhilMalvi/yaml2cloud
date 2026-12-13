resource "aws_sns_topic" "this" {
  name = var.name
}
# Attachment: topic -> queues (fan-out)
resource "aws_sns_topic_subscription" "queue" {
  for_each  = var.queue_arns
  topic_arn = aws_sns_topic.this.arn
  protocol  = "sqs"
  endpoint  = each.value
}
resource "aws_sqs_queue_policy" "this" {
  for_each  = var.queue_arns
  queue_url = var.queue_urls[each.key]
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "sns.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = each.value
      Condition = { ArnEquals = { "aws:SourceArn" = aws_sns_topic.this.arn } }
    }]
  })
}
