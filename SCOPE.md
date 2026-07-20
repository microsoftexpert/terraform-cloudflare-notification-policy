# SCOPE.md — terraform-cloudflare-notification-policy

## Design intent

Manage a single alerting notification policy as a standalone primitive: bind an
event (`alert_type`) to one or more delivery mechanisms, optionally narrowed by
alert-type-specific filters. Alerting is an operational-security control, so a
policy is enabled by default and must name at least one destination.

## In scope

- `cloudflare_notification_policy.this` — one notification policy (single keystone).

## Out of scope / consumed by id

- Destinations (verified emails, PagerDuty/webhook integrations) — referenced by id, created out of band.
- Monitored resources (pools, zones, tunnels, health checks) — referenced by id inside `filters`.

## Consumes

| Input | Type | Source module |
|---|---|---|
| account_id | string | the account |
| policy | object({ name, alert_type, enabled?, description?, alert_interval?, mechanisms, filters? }) | caller (destination ids, filter ids) |

## 🔑 Required Cloudflare API Token Permissions

- Notifications Read
- Notifications Write

## Cloudflare Prerequisites

- A Cloudflare account and its `account_id`.
- Destinations already configured: verified alert email(s) and any PagerDuty/webhook integrations (referenced by id).

## Emits

| Output | Description | Consumed by |
|---|---|---|
| id | Policy UUID | audit |
| account_id | Account scope (echoed) | composition |
| name | Policy name | audit |
| alert_type | Triggering event type | audit |
| enabled | Whether the policy is active | posture checks |

## Provider gotchas

- `alert_type` is a large, evolving enum; this module does not hard-validate it (Cloudflare adds types frequently).
- `mechanisms` is a required single nested attribute; this module rejects an all-empty mechanisms.
- `filters` fields are all `list(string)` and are alert-type-specific — a field used by one alert type is ignored by others.
- Destinations must already exist; the module references them by id.

## Design decisions

- Per this module suite's secure/operational-default convention, `enabled` defaults to `true` and a policy must name at least one destination, so alerting is never silently off.
- Per this suite's typing convention, `mechanisms` and the full `filters` object are typed so a malformed mechanism fails at parse time, while the volatile `alert_type` enum is left to the provider to validate.
- Per this suite's identity convention, the policy `id` is emitted first, with `account_id` echoed for composition.
- No universal tail: `cloudflare_notification_policy` has neither a `tags` nor a `timeouts` field, and none is added.
