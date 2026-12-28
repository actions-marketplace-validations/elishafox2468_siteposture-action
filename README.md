# SitePosture Website Security Headers Check

A free GitHub Action that scans your website's **security headers** (CSP, HSTS, X-Frame-Options, Referrer-Policy, Permissions-Policy, X-Content-Type-Options), **HTTPS redirects** and **launch readiness** (title, canonical, noindex, Open Graph, robots.txt, sitemap), then fails the job when the grade drops below your threshold.

No API key, no sign-up. Powered by [SitePosture](https://siteposture.domainposture-hq.workers.dev).

## Usage

```yaml
name: Website security check
on:
  push:
    branches: [main]
  schedule:
    - cron: "0 6 * * 1"   # every Monday
jobs:
  siteposture:
    runs-on: ubuntu-latest
    steps:
      - uses: elishafox2468/siteposture-action@v1
        with:
          urls: example.com, https://staging.example.com
          min-grade: B
```

Run it after a deploy to catch a missing header or an accidental `noindex` before users and search engines do.

## Inputs

| Input | Required | Default | Description |
|---|---|---|---|
| `urls` | yes | | Comma- or newline-separated sites |
| `min-grade` | no | `B` | Lowest acceptable letter grade (A–F) |
| `fresh` | no | `true` | Skip the 10-minute cache and force a new scan |

## Outputs

| Output | Description |
|---|---|
| `report` | Markdown table with each site's grade and scores |
| `lowest-grade` | Lowest grade across scanned sites |

Every run writes a table to the job summary with a link to the full report and copy-paste fixes for each site.

## Badge

Show your grade in your README:

```markdown
[![SitePosture](https://siteposture.domainposture-hq.workers.dev/badge/example.com.svg)](https://siteposture.domainposture-hq.workers.dev/scan/example.com)
```

## Continuous monitoring

CI checks run when your pipeline runs. To scan client sites on a schedule, get email alerts when a header disappears, and send white-label reports, see [SitePosture plans](https://siteposture.domainposture-hq.workers.dev/pricing).

Also check email security (SPF, DKIM, DMARC) with the companion [DomainPosture action](https://github.com/marketplace/actions/domainposture-email-security-check).

## License

MIT
