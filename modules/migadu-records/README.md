# migadu-records

Creates the DNS records to host a domain's email in [Migadu](https://migadu.com).

The module only manages DNS. Add the domain and its mailboxes in Migadu
separately.

## Usage

```hcl
module "migadu" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/migadu-records?ref=<commit-sha>"

  domain              = "example.com"
  hosted_email_verify = "abcd1234"
  default_ttl         = "3600"
  cloudflare_zone_id  = var.cloudflare_zone_id
}
```

## Resources

All resources are `cloudflare_dns_record`, without the Cloudflare proxy:

| Type | Name | Purpose |
| ---- | ---- | ------- |
| `MX` | `@` | Migadu mail servers, priorities 10 and 20 |
| `TXT` | `@` | SPF, allowing only Migadu (`-all`) |
| `TXT` | `@` | Domain verification |
| `TXT` | `_dmarc` | [DMARC policy](#dmarc) |
| `CNAME` | `key1._domainkey` to `key3._domainkey` | DKIM keys |
| `CNAME` | `autoconfig` | Thunderbird automatic configuration |
| `SRV` | `_autodiscover._tcp` | Outlook automatic configuration |
| `SRV` | `_submissions._tcp`, `_imaps._tcp`, `_pop3s._tcp` | SMTP, IMAP and POP3 servers |

The names are relative to the zone, so the module only supports the zone's apex
domain.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `domain` | Zone domain | `string` | n/a | yes |
| `hosted_email_verify` | Verification code from the Migadu dashboard, without the `hosted-email-verify=` prefix | `string` | n/a | yes |
| `default_ttl` | TTL of the records in seconds, `1` for automatic | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID | `string` | n/a | yes |

This module has no outputs.

## DMARC

The policy is fixed: messages that fail are quarantined (`p=quarantine`), with
strict DKIM and SPF alignment. Reports are sent to `dmarcreport@<domain>`, so
create that mailbox or alias in Migadu to receive them.

## Permissions

The API token used by the provider needs:

- Zone > DNS > Edit
