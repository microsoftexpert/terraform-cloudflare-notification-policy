variable "account_id" {
  type        = string
  description = <<-EOT
    Identifier of the Cloudflare account this notification policy belongs to.

    Per-resource scope anchor (a normal module input), not provider
    configuration — the provider block never carries an account.
  EOT

  validation {
    condition     = length(var.account_id) > 0
    error_message = "account_id must be a non-empty Cloudflare account identifier."
  }
}

variable "policy" {
  description = <<-EOT
    The alerting notification policy: which event (`alert_type`) triggers a
    dispatch, where it is sent (`mechanisms`), and an optional subset of events
    to match (`filters`).

    object({
      name           = string                     # policy name (REQUIRED)
      alert_type     = string                     # which event triggers the alert (REQUIRED; a large Cloudflare enum,
                                                   #   e.g. "http_alert_origin_error", "advanced_ddos_attack_l7_alert",
                                                   #   "load_balancing_health_alert", "ssl_..._expiration_type", ...)
      enabled        = optional(bool, true)         # SECURE/OPERATIONAL DEFAULT true: an enabled policy actually alerts
      description    = optional(string)
      alert_interval = optional(string)            # how often to re-alert from the same incident (alert-type dependent)
      mechanisms = object({                        # REQUIRED destinations; supply at least one channel
        email     = optional(list(object({ id = string })), [])  # id = destination email address
        pagerduty = optional(list(object({ id = string })), [])  # id = PagerDuty integration UUID
        webhooks  = optional(list(object({ id = string })), [])  # id = webhook UUID
      })
      filters = optional(object({                  # alert-type-specific filters; each is a list of strings
        # (all optional; usage depends on alert_type)
        actions, affected_asns, affected_components, affected_locations, airport_code,
        alert_trigger_preferences, alert_trigger_preferences_value, enabled, environment,
        event, event_source, event_type, group_by, health_check_id, incident_impact,
        input_id, insight_class, limit, logo_tag, megabits_per_second, new_health,
        new_status, packets_per_second, pool_id, pop_names, product, project_id, protocol,
        query_tag, requests_per_second, selectors, services, slo, status, target_hostname,
        target_ip, target_zone_name, traffic_exclusions, tunnel_id, tunnel_name, type,
        where, zones
      }))
    })
  EOT
  type = object({
    name           = string
    alert_type     = string
    enabled        = optional(bool, true)
    description    = optional(string)
    alert_interval = optional(string)
    mechanisms = object({
      email     = optional(list(object({ id = string })), [])
      pagerduty = optional(list(object({ id = string })), [])
      webhooks  = optional(list(object({ id = string })), [])
    })
    filters = optional(object({
      actions                         = optional(list(string))
      affected_asns                   = optional(list(string))
      affected_components             = optional(list(string))
      affected_locations              = optional(list(string))
      airport_code                    = optional(list(string))
      alert_trigger_preferences       = optional(list(string))
      alert_trigger_preferences_value = optional(list(string))
      enabled                         = optional(list(string))
      environment                     = optional(list(string))
      event                           = optional(list(string))
      event_source                    = optional(list(string))
      event_type                      = optional(list(string))
      group_by                        = optional(list(string))
      health_check_id                 = optional(list(string))
      incident_impact                 = optional(list(string))
      input_id                        = optional(list(string))
      insight_class                   = optional(list(string))
      limit                           = optional(list(string))
      logo_tag                        = optional(list(string))
      megabits_per_second             = optional(list(string))
      new_health                      = optional(list(string))
      new_status                      = optional(list(string))
      packets_per_second              = optional(list(string))
      pool_id                         = optional(list(string))
      pop_names                       = optional(list(string))
      product                         = optional(list(string))
      project_id                      = optional(list(string))
      protocol                        = optional(list(string))
      query_tag                       = optional(list(string))
      requests_per_second             = optional(list(string))
      selectors                       = optional(list(string))
      services                        = optional(list(string))
      slo                             = optional(list(string))
      status                          = optional(list(string))
      target_hostname                 = optional(list(string))
      target_ip                       = optional(list(string))
      target_zone_name                = optional(list(string))
      traffic_exclusions              = optional(list(string))
      tunnel_id                       = optional(list(string))
      tunnel_name                     = optional(list(string))
      type                            = optional(list(string))
      where                           = optional(list(string))
      zones                           = optional(list(string))
    }))
  })

  validation {
    condition     = length(var.policy.name) > 0 && length(var.policy.alert_type) > 0
    error_message = "policy.name and policy.alert_type must both be non-empty."
  }

  validation {
    condition     = (length(var.policy.mechanisms.email) + length(var.policy.mechanisms.pagerduty) + length(var.policy.mechanisms.webhooks)) > 0
    error_message = "policy.mechanisms must specify at least one destination (email, pagerduty, or webhooks)."
  }
}
