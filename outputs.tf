output "id" {
  description = "UUID of the notification policy (primary cross-module reference)."
  value       = cloudflare_notification_policy.this.id
}

output "account_id" {
  description = "Account the policy belongs to (echoed for composition)."
  value       = var.account_id
}

output "name" {
  description = "The notification policy name."
  value       = cloudflare_notification_policy.this.name
}

output "alert_type" {
  description = "The event type that triggers this notification."
  value       = cloudflare_notification_policy.this.alert_type
}

output "enabled" {
  description = "Whether the notification policy is enabled."
  value       = cloudflare_notification_policy.this.enabled
}
