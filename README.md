# 🔔 Cloudflare **Notification Policy** Terraform Module

> Manage a Cloudflare **alerting notification policy** — which event fires, where it goes, and on what subset — targeting `cloudflare/cloudflare ~> 5.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/cloudflare%2Fcloudflare-~%3E%205.0-F38020?logo=cloudflare&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages one `cloudflare_notification_policy`:

- 🔔 **Event → destination** — pick an `alert_type` and route it to one or more mechanisms (email, PagerDuty, webhook).
- 🎯 **Scoped filters** — narrow an alert to specific pools, zones, health checks, or thresholds.
- ✅ **Enabled by default** — a policy actually alerts the moment it exists.

> 💡 **Why it matters:** alerting is an operational-security control — you can't respond to a DDoS, an origin outage, or an expiring certificate you're never told about. This module makes routing explicit and enabled by default.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  acct["Cloudflare account (account_id)"]:::ext
  np["terraform-cloudflare-notification-policy (this module)"]:::this
  res["cloudflare_notification_policy"]:::keystone
  dst["Destinations: email / PagerDuty / webhook (by id)"]:::ext
  src["Monitored resources (pools, zones, tunnels)"]:::ext

  acct -->|"account_id"| np
  src -->|"filter ids"| np
  np -->|"manages"| res
  np -->|"dispatches to"| dst

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef keystone fill:#FBAD41,color:#000,stroke:#FBAD41;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

## 🧬 What this module builds

```mermaid
graph TD
  aid["account_id"]:::in
  p["policy = name, alert_type, mechanisms, filters"]:::in
  this["cloudflare_notification_policy.this"]:::this
  oid["output: id"]:::out
  oat["output: alert_type"]:::out
  oen["output: enabled"]:::out

  aid --> this
  p --> this
  this --> oid
  this --> oat
  this --> oen

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `cloudflare_notification_policy` | `this` | 1 (keystone) | An alerting notification policy. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `cloudflare/cloudflare ~> 5.0` |
| Provider block | **None** — the caller configures the provider and supplies `CLOUDFLARE_API_TOKEN` out of band. |
| Scope | `account_id` (per-resource input, not provider config). |

**Schema notes that bite** (verified against the live provider schema):

- ⚠️ **`alert_type` is a large, evolving enum** (60+ values). This module does not hard-validate it — pass a valid current type (e.g. `http_alert_origin_error`, `advanced_ddos_attack_l7_alert`, `load_balancing_health_alert`, `dedicated_ssl_certificate_event_type`).
- ⚠️ **`mechanisms` is required** and must name at least one destination; this module rejects an all-empty mechanisms.
- ℹ️ **`filters` fields are all `list(string)`** and are alert-type-specific — a field used by one alert type is ignored by another. Set only what your `alert_type` documents.
- ℹ️ **Destinations must already exist** — email addresses verified, PagerDuty/webhook integrations created; you reference them by id.
- ℹ️ **`enabled` defaults to true.**

## 🔑 Required Cloudflare API Token Permissions

- `Notifications` · **Read**
- `Notifications` · **Write**

## Cloudflare Prerequisites

- A Cloudflare account and its `account_id`.
- The **destinations** already configured: verified alert email(s), and any PagerDuty/webhook integrations (you reference their ids).

## 📁 Module Structure

```
terraform-cloudflare-notification-policy/
├── providers.tf     # terraform{} + required_providers (cloudflare ~> 5.0); no provider block
├── variables.tf     # account_id + policy{} — alert_type + mechanisms (required) + filters
├── main.tf          # cloudflare_notification_policy.this
├── outputs.tf       # id first, then account_id, name, alert_type, enabled
├── README.md        # this document
├── SCOPE.md         # cross-module contract
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
provider "cloudflare" {}
# export CLOUDFLARE_API_TOKEN=... (scoped to Notifications)

module "origin_alerts" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "origin-errors"
    alert_type = "http_alert_origin_error"
    mechanisms = { email = [{ id = "ops@example.com" }] }
  }
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `account_id` | `string` | the account |
| `policy` | `object({...})` | caller (destination ids, filter ids) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Policy UUID | audit |
| `account_id` | Account scope (echoed) | composition |
| `name` | Policy name | audit |
| `alert_type` | Triggering event type | audit |
| `enabled` | Whether the policy is active | posture checks |

## 📚 Example Library

<details><summary><strong>1 · Minimal — email on origin errors</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "origin-errors"
    alert_type = "http_alert_origin_error"
    mechanisms = { email = [{ id = "ops@example.com" }] }
  }
}
```

</details>

<details><summary><strong>2 · DDoS L7 alert</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "l7-ddos"
    alert_type = "advanced_ddos_attack_l7_alert"
    mechanisms = { email = [{ id = "secops@example.com" }] }
  }
}
```

</details>

<details><summary><strong>3 · Multiple channels</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "critical"
    alert_type = "http_alert_origin_error"
    mechanisms = {
      email     = [{ id = "ops@example.com" }]
      pagerduty = [{ id = var.pagerduty_integration_id }]
      webhooks  = [{ id = var.slack_webhook_id }]
    }
  }
}
```

> 🔔 Fan a critical alert out to email, PagerDuty, and a chat webhook at once.
</details>

<details><summary><strong>4 · SSL certificate expiration</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "cert-expiry"
    alert_type = "dedicated_ssl_certificate_event_type"
    mechanisms = { email = [{ id = "pki@example.com" }] }
  }
}
```

> 🔒 Never be surprised by an expired certificate again.
</details>

<details><summary><strong>5 · Load balancing health with a pool filter</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "lb-health"
    alert_type = "load_balancing_health_alert"
    mechanisms = { email = [{ id = "ops@example.com" }] }
    filters    = { pool_id = [var.pool_id] }
  }
}
```

</details>

<details><summary><strong>6 · Health-check status filter</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "hc-down"
    alert_type = "health_check_status_notification"
    mechanisms = { email = [{ id = "ops@example.com" }] }
    filters    = { health_check_id = [var.health_check_id], status = ["Unhealthy"] }
  }
}
```

</details>

<details><summary><strong>7 · Disabled policy (staged)</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "staged"
    alert_type = "http_alert_origin_error"
    enabled    = false
    mechanisms = { email = [{ id = "ops@example.com" }] }
  }
}
```

</details>

<details><summary><strong>8 · Re-alert interval</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name           = "recurring-ddos"
    alert_type     = "advanced_ddos_attack_l7_alert"
    alert_interval = "1h"
    mechanisms     = { email = [{ id = "secops@example.com" }] }
  }
}
```

</details>

<details><summary><strong>9 · Tunnel health event</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "tunnel-down"
    alert_type = "tunnel_health_event"
    mechanisms = { pagerduty = [{ id = var.pagerduty_integration_id }] }
    filters    = { tunnel_id = [var.tunnel_id], new_status = ["inactive"] }
  }
}
```

</details>

<details><summary><strong>10 · DDoS L4 with thresholds</strong></summary>

```hcl
module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "l4-ddos"
    alert_type = "advanced_ddos_attack_l4_alert"
    mechanisms = { email = [{ id = "secops@example.com" }] }
    filters    = { packets_per_second = ["10000"], protocol = ["tcp"] }
  }
}
```

</details>

<details><summary><strong>11 · Many policies from one definition (for_each)</strong></summary>

```hcl
locals {
  policies = {
    origin = { alert_type = "http_alert_origin_error" }
    ddos   = { alert_type = "advanced_ddos_attack_l7_alert" }
  }
}

module "np" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  for_each   = local.policies
  account_id = var.cloudflare_account_id
  policy = {
    name       = each.key
    alert_type = each.value.alert_type
    mechanisms = { email = [{ id = "ops@example.com" }] }
  }
}
```

</details>

<details><summary><strong>12 · 🏗️ End-to-end composition — alert on a pool you manage</strong></summary>

```hcl
provider "cloudflare" {}

variable "cloudflare_account_id" { type = string }

module "pool" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-load-balancer-pool.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  pool       = { name = "web-origins", origins = [{ address = "203.0.113.10" }] }
}

module "pool_health_alert" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-notification-policy.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  policy = {
    name       = "web-origins-health"
    alert_type = "load_balancing_health_alert"
    mechanisms = { email = [{ id = "ops@example.com" }] }
    filters    = { pool_id = [module.pool.id] } # <-- alert scoped to this pool
  }
}
```

> 🏗️ The pool module owns the origins; this module alerts precisely when *that* pool's health changes.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `account_id` | `string` | ✅ | — | Account the policy belongs to. |
| `policy` | `object({...})` | ✅ | — | Alert type, mechanisms (required), filters. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "policy" {
  type = object({
    name           = string
    alert_type     = string # large Cloudflare enum (not hard-validated here)
    enabled        = optional(bool, true)
    description    = optional(string)
    alert_interval = optional(string)
    mechanisms = object({
      email     = optional(list(object({ id = string })), [])
      pagerduty = optional(list(object({ id = string })), [])
      webhooks  = optional(list(object({ id = string })), [])
    })
    filters = optional(object({ /* 43 alert-type-specific list(string) fields: pool_id, zones, health_check_id, ... */ }))
  })
  # validation: name & alert_type non-empty; at least one mechanism destination
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Policy UUID | Primary reference. |
| `account_id` | Account scope (echoed) | For composition. |
| `name` | Policy name | — |
| `alert_type` | Triggering event | — |
| `enabled` | Active | — |

## 🧠 Architecture Notes

- **Required mechanisms.** The `mechanisms` object is required and validated to name at least one destination — a policy that alerts nowhere is rejected.
- **Alert-type-specific filters.** The `filters` object is fully typed (43 `list(string)` fields), but which fields matter depends entirely on `alert_type`. Set only the ones your alert type documents; others are ignored.
- **Destinations are references.** Emails must be verified and PagerDuty/webhook integrations must exist; this module wires ids, it does not create destinations.
- **Enabled by default.** A newly-created policy is active, so protection isn't left off by omission.

## 🧱 Design Principles

| Concern | Secure/operational default | How to opt out (deliberately) |
|---|---|---|
| `policy.enabled` | `true` — the policy alerts | Set `false` to stage it. |
| `mechanisms` | Required, ≥1 destination | n/a — an alert-nowhere policy is rejected. |
| Secrets | None accepted or emitted | n/a. |

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin by immutable tag `?ref=v1.0.0`, never a branch.

## 🧪 Testing

- ✅ `terraform validate` — parses `policy`, enforces non-empty name/alert_type and at least one mechanism.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ Not offline: whether `alert_type` is currently valid, and whether destination ids exist, is only checked at a real `plan`/`apply`.

## 💬 Example Output

```text
$ terraform output
account_id = "023e105f4ecef8ad9ca31a8372d0c353"
alert_type = "http_alert_origin_error"
enabled    = true
id         = "0da2b59e8e1e46f7a1a1f0a2b3c4d5e6"
name       = "origin-errors"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `mechanisms must specify at least one destination` | All channels empty | Add an email / pagerduty / webhook id. |
| Apply fails: invalid alert_type | Stale or misspelled type | Use a current alert type from Cloudflare's available-alerts endpoint. |
| No alerts arrive | Destination not verified / wrong id | Verify the email or check the integration id. |
| Filter has no effect | Field not used by this alert_type | Set only filters documented for your alert type. |
| Provider auth error | No/insufficient token | Configure the provider with a Notifications token. |

## 🔗 Related Docs

- Cloudflare provider — [`cloudflare_notification_policy`](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/notification_policy)
- Sibling module: `terraform-cloudflare-load-balancer-pool` (a common alert source)
- This module's `SCOPE.md` — the cross-module contract.

---

> 🧡 *"Infrastructure as Code should be standardized, consistent, and secure."*
