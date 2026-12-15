# Track Record Assets — Production Website

Static HTML site for [Track Record Assets](https://trackrecordassets.com), a multifamily real estate investment firm for accredited investors.

## Architecture

```
14 HTML pages (static, no build step)
├── Hosting: Cloudflare Pages (production) / Netlify (staging)
├── Forms: HubSpot (portal 24405170)
├── Scheduling: HubSpot Meetings
├── Analytics: HubSpot tracking on all pages
├── Videos: YouTube embeds (10 real videos)
└── Domain: trackrecordassets.com
```

## Pages

| Page | File | Description |
|------|------|-------------|
| Home | index.html | Hero, scorecard, playbook, team, property |
| Strategy | strategy.html | Buy/Finance/Operate framework |
| Track Record | track-record.html | Scorecard, case studies |
| About | about.html | 7 team members, media, values |
| Videos | videos.html | 10 YouTube videos |
| Blog | blog.html | 9 article cards |
| Resources | resources.html | Market notes, education |
| Contact | contact.html | HubSpot form, deal flow |
| FAQ | faq.html | 11 accordion items |
| Learn More | learnmore.html | Landing page |
| Privacy | privacy.html | Privacy Policy |
| Terms | terms.html | Terms & Conditions |
| Disclaimers | disclaimers.html | Investment disclaimers |
| 404 | 404.html | Error page |

## Deploy

See [DEPLOY.md](DEPLOY.md) for full instructions.

```bash
# Quick: push to GitHub, auto-deploys via GitHub Actions
git push origin main

# Manual: deploy to Cloudflare
wrangler pages deploy . --project-name=tra-website
```

## Design

- Fonts: Source Serif 4 + Source Sans 3
- Colors: #F6F4EF (cream), #0B2A4A (navy), #C7A35A (gold)
- Two-row header (utility bar + main nav)
- Semi-transparent nav on scroll
