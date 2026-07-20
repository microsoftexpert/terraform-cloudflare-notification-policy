# ── Keystone: an alerting notification policy ──────────────────────────────────
# mechanisms is a required single nested attribute; unused channels render to
# null (not empty lists). At least one channel is guaranteed by validation.
resource "cloudflare_notification_policy" "this" {
  account_id     = var.account_id
  name           = var.policy.name
  alert_type     = var.policy.alert_type
  enabled        = var.policy.enabled
  description    = try(var.policy.description, null)
  alert_interval = try(var.policy.alert_interval, null)

  mechanisms = {
    email     = length(var.policy.mechanisms.email) > 0 ? var.policy.mechanisms.email : null
    pagerduty = length(var.policy.mechanisms.pagerduty) > 0 ? var.policy.mechanisms.pagerduty : null
    webhooks  = length(var.policy.mechanisms.webhooks) > 0 ? var.policy.mechanisms.webhooks : null
  }

  filters = try(var.policy.filters, null)
}
