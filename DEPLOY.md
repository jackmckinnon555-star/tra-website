# Deployment Guide — Track Record Assets

## Quick Start

```bash
# Push to GitHub
git add -A && git commit -m "Production site" && git push origin main

# Deploy manually to Cloudflare
wrangler pages deploy . --project-name=tra-website
```

---

## Step-by-Step: First Deployment to Cloudflare Pages

### 1. Push to GitHub
```bash
cd D:/Claude/tra-production
git add -A
git commit -m "Production-ready site"
git remote add origin https://github.com/YOUR_USERNAME/tra-website.git
git push -u origin main
```

### 2. Create Cloudflare Pages Project
1. dash.cloudflare.com → Workers & Pages → Create → Pages → Connect to Git
2. Select `tra-website` repo
3. Build command: **(leave blank)**
4. Build output directory: **/**
5. Click "Save and Deploy" — live at `tra-website.pages.dev` in ~30 seconds

### 3. Connect trackrecordassets.com
1. Pages project → Custom domains → Add `trackrecordassets.com`
2. Add DNS records at your registrar:
   - A record: `@` → Cloudflare IP (shown in dashboard)
   - CNAME: `www` → `tra-website.pages.dev`
3. SSL activates automatically
4. Enable "Force HTTPS"

### 4. Transfer Domain from Squarespace (Optional)
1. Squarespace → Settings → Domains → disable Domain Lock
2. Domains → Transfer Out → get EPP code
3. Cloudflare → Domain Registration → Transfer → enter EPP code (~$10-15)
4. Wait 5-7 days

### 5. Set Up Auto-Deploy (GitHub Actions)
Add these secrets to GitHub repo (Settings → Secrets → Actions):
- `CLOUDFLARE_API_TOKEN` — from Cloudflare My Profile → API Tokens
- `CLOUDFLARE_ACCOUNT_ID` — from Cloudflare dashboard URL

Every push to `main` auto-deploys.

### 6. Post-Launch
1. Submit sitemap: Google Search Console → `trackrecordassets.com/sitemap.xml`
2. Test all forms on production domain
3. Monitor Search Console for crawl errors (daily, 1 week)
4. Keep Squarespace active 30 days as fallback

---

## URL Redirects (Squarespace → New Site)

The `_redirects` file handles these automatically:

| Old Squarespace URL | New URL |
|---------------------|---------|
| /team | /about.html |
| /videos-1 | /videos.html |
| /join-the-deal-flow-list | /contact.html |
| /terms-and-conditions | /terms.html |
| /privacy-policy | /privacy.html |
| /northside-upgrade | /track-record.html |
| /learnmore | /learnmore.html |
| /blog/:slug | /blog.html |
| /cart | / |

Plus clean URL fallbacks (/about → /about.html, etc.)

---

## Manual Deploy Commands

**Staging (Netlify):**
```bash
NETLIFY_AUTH_TOKEN=xxx bash scripts/deploy-staging.sh
```

**Production (Cloudflare):**
```bash
bash scripts/deploy-production.sh
```

**Verify:**
```bash
bash scripts/verify.sh https://trackrecordassets.com
```

---

## Key Credentials

| Service | Value |
|---------|-------|
| HubSpot Portal | 24405170 |
| HubSpot Meeting | meetings.hubspot.com/bailey/in-person-meeting-rr |
| Contact Form | 44c5634d-fe17-42e5-a26d-2bfaf8bc23c2 |
| Learnmore Form | 35616d99-6746-473e-9216-10677c691b0c |
| Netlify Site | 4059cef5-c464-4486-86b5-9fbfa4a3ee47 |

---

## Rollback

Cloudflare Pages: Deployments → click previous → "Rollback to this deploy"
Or: `git revert HEAD && git push`
