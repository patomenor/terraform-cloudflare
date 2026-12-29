# mailgun-records

Creates a sending domain in [Mailgun](https://www.mailgun.com), an SMTP
credential with a random password, and the domain's DNS records in Cloudflare.

## Usage

```hcl
module "mailgun" {
  source = "git::https://github.com/patomenor/terraform-cloudflare.git//modules/mailgun-records?ref=<commit-sha>"

  domain             = "example.com"
  subdomain          = "mail"
  mailgun_dmarc      = "v=DMARC1; p=none;"
  mailgun_smtp_host  = "smtp.eu.mailgun.org"
  default_ttl        = "3600"
  cloudflare_zone_id = var.cloudflare_zone_id
}
```

This creates the Mailgun domain `mail.example.com`, in the EU region.

The Mailgun provider reads its API key from the environment:

```sh
export MAILGUN_API_KEY="..."
```

## Resources

| Resource | Purpose |
| -------- | ------- |
| `mailgun_domain` | The domain `<subdomain>.<domain>`, with open and click tracking |
| `mailgun_domain_credential` | SMTP credential |
| `random_password` | Password of the credential, replaced when the domain or region changes |
| `cloudflare_dns_record` | Sending and receiving records requested by Mailgun, and [DMARC](#dmarc) |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| `domain` | Zone domain | `string` | n/a | yes |
| `subdomain` | Subdomain used to send emails | `string` | n/a | yes |
| `cloudflare_zone_id` | Zone ID | `string` | n/a | yes |
| `default_ttl` | TTL of the records in seconds, `1` for automatic | `string` | n/a | yes |
| `mailgun_dmarc` | Full content of the [DMARC](#dmarc) record | `string` | n/a | yes |
| `mailgun_region` | [Mailgun region](#region-and-smtp-host), `us` or `eu` | `string` | `"eu"` | no |
| `mailgun_smtp_host` | [SMTP host](#region-and-smtp-host), only returned in the `host` output | `string` | `"smtp.mailgun.org"` | no |
| `mailgun_smtp_port` | SMTP port, only returned in the `port` output | `number` | `587` | no |
| `mailgun_username` | Local part of the SMTP credential, the part before `@` | `string` | `"no-reply"` | no |
| `mailgun_dkim_key_size` | DKIM key size in bits | `number` | `2048` | no |
| `mailgun_spam_action` | Spam filter action for received messages, `disabled` or `tag` | `string` | `"disabled"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| `domain` | Mailgun domain, `<subdomain>.<domain>` |
| `region` | Mailgun region |
| `host` | SMTP host |
| `port` | SMTP port |
| `username` | Local part of the credential. The full address is `<username>@<subdomain>.<domain>` |
| `password` | Password of the credential |

When re-exporting the password from the root module, mark the output as
sensitive:

```hcl
output "mailgun_password" {
  value     = module.mailgun.password
  sensitive = true
}
```

The password is also stored in the state, so keep the state private.

## Region and SMTP host

The defaults don't match: `mailgun_region` is `eu`, but `mailgun_smtp_host` is
the US host. Set both for the same region:

| `mailgun_region` | `mailgun_smtp_host` |
| ---------------- | ------------------- |
| `eu` | `smtp.eu.mailgun.org` |
| `us` | `smtp.mailgun.org` |

## DMARC

The DMARC record is always created as `_dmarc.mail`, whatever the `subdomain`.
With a `subdomain` other than `mail`, it does not apply to the Mailgun domain.

## Permissions

The Cloudflare API token used by the provider needs:

- Zone > DNS > Edit
