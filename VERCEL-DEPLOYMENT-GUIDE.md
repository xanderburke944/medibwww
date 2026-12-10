# MediBurgh Vercel deployment guide

This guide connects `xanderburke944/medibwww` to Vercel, deploys the static site from `main`, attaches a custom domain, and verifies the public production deployment.

## 1. Prepare the repository

The repository is ready for a static Vercel deployment:

- Repository: `https://github.com/xanderburke944/medibwww`
- Production branch: `main`
- Static output directory: `public`
- Build command: `true`
- Vercel configuration: `vercel.json`
- Current placeholder canonical host: `https://medib.vercel.app`

The `vercel.json` file controls the build output, clean URLs, cache policy, and response security headers. Do not add a framework preset or install command for this static project.

## 2. Import the GitHub repository into Vercel

1. Sign in to [Vercel](https://vercel.com).
2. Select the correct account or team.
3. Choose **Add New → Project**.
4. Select **Import Git Repository** and connect GitHub if it is not already connected.
5. Select `xanderburke944/medibwww`.
6. Set the production branch to `main`.
7. Review the project settings. They should be:

   - Framework Preset: **Other**
   - Root Directory: `.`
   - Build Command: `true`
   - Output Directory: `public`
   - Install Command: blank

8. Click **Deploy**.

Vercel should detect the committed `vercel.json`. Future pushes to `main` should create production deployments. Pull requests and other branches can create preview deployments if that option is enabled.

## 3. Make the deployment public

Open **Project Settings → Deployment Protection** and review the production settings. Disable password protection, Vercel Authentication, or other production access controls if the site is intended to be publicly accessible.

Test the generated Vercel URL in a private browser window. It must show the MediBurgh landing page without redirecting to a Vercel or Manus login screen.

## 4. Add the custom domain in Vercel

Use the final domain you control. For MediBurgh, the intended domain has been `mediburgh.co.za`.

1. Open the Vercel project.
2. Select **Settings → Domains**.
3. Select **Add Domain**.
4. Add the apex domain, such as `mediburgh.co.za`.
5. Add `www.mediburgh.co.za` as a second domain if you want both hostnames to work.
6. Choose one hostname as the primary domain. Use the same hostname in the canonical URL, sitemap, Open Graph URL, and structured data.

Vercel will show the exact DNS records required for the project. Use those values rather than copying records from another project.

## 5. Configure DNS at the registrar

If DNS remains with the current registrar, add the records Vercel displays in the Domains panel.

For an apex domain, Vercel normally requests an `A` record. For a subdomain such as `www`, Vercel normally requests a `CNAME` record. The exact values can vary, so use Vercel's current recommendation.

Typical record shape:

| Host | Type | Value | Purpose |
|---|---|---|---|
| `@` | `A` | Value shown by Vercel | Apex domain to Vercel |
| `www` | `CNAME` | Value shown by Vercel | `www` hostname to Vercel |

Before saving the records:

- Remove conflicting `A`, `AAAA`, or `CNAME` records for the same hostname.
- Keep unrelated mail records such as `MX`, SPF, DKIM, and DMARC records.
- Disable registrar URL forwarding for the domain.
- Remove old hosting records only after confirming the new Vercel records.
- Lower the DNS TTL temporarily if a faster migration is important.

An alternative is to move the domain's nameservers to Vercel. Use this only if you want Vercel to manage the entire DNS zone. Do not change nameservers without first copying all required mail and verification records.

## 6. Verify DNS and HTTPS

DNS changes can take time to propagate. Check both hostnames from a terminal:

```bash
dig +short mediburgh.co.za A
dig +short www.mediburgh.co.za CNAME
```

If using the Vercel CLI, the equivalent workflow is:

```bash
vercel domains list
vercel domains verify mediburgh.co.za --project <vercel-project-name>
vercel domains verify www.mediburgh.co.za --project <vercel-project-name>
vercel certs list
```

Vercel provisions the SSL certificate after DNS verification succeeds. Wait until the domain shows as verified and the certificate is issued before switching marketing links or advertising traffic.

## 7. Replace the placeholder canonical host

Once the final custom domain is verified, replace `https://medib.vercel.app` with the chosen canonical host in:

- `index.html`
- `public/index.html`
- `sitemap.xml`
- `robots.txt`

Update all related SEO URLs in the HTML, including:

- `rel="canonical"`
- `rel="sitemap"`
- `og:url`
- `og:image` and `og:image:secure_url`
- `twitter:image`
- JSON-LD `Organization` and `WebSite` URLs

Keep the contact email address separate from the website host. The email should not be changed just because the canonical domain changes.

Before committing, confirm that no placeholder host remains:

```bash
grep -RIn "medib.vercel.app" index.html public/index.html sitemap.xml robots.txt
```

The command should return no matches after the final-domain update.

The current repository also references `/assets/mediburgh-branding-kit.jpg` as a social preview image, but that file is not present in `public/assets/`. Add the intended image before launch or change the Open Graph and Twitter image URLs to an asset that exists.

Commit and push the final-domain update:

```bash
git add index.html public/index.html sitemap.xml robots.txt

git commit -m "Set production custom domain URLs"
git push origin main
git push github main
```

## 8. Verify the public production site

Run these checks after Vercel finishes the production deployment:

```bash
curl -sSIL https://mediburgh.co.za/
curl -sS https://mediburgh.co.za/robots.txt
curl -sS https://mediburgh.co.za/sitemap.xml
curl -sSIL https://mediburgh.co.za/assets/mediburgh-primary-logo-transparent.webp
```

Confirm the following:

- The homepage returns `200` after any intended redirect.
- HTTPS is active and there are no certificate warnings.
- The page title contains MediBurgh.
- The page displays the logo, typography, styles, and hero content.
- `/robots.txt` returns the expected sitemap URL.
- `/sitemap.xml` contains the final canonical domain.
- The logo and favicon return `200`.
- The response includes `X-Content-Type-Options: nosniff`.
- The response includes `X-Frame-Options: DENY`.
- The response includes the configured referrer and permissions policies.
- Static assets include the intended cache policy in production.
- The page source contains one canonical URL for the final domain.

Also test the secondary hostname, if configured:

```bash
curl -sSIL https://www.mediburgh.co.za/
```

It should either serve the site or redirect to the selected primary hostname.

## 9. Run the final production audit

Run Lighthouse against the actual public Vercel or custom-domain URL, not only localhost:

```bash
npx --yes lighthouse https://mediburgh.co.za/ \
  --output=json --output=html \
  --output-path=reports/lighthouse-production-final \
  --only-categories=performance,seo
```

Review the results for:

- Performance and SEO scores.
- Canonical URL correctness.
- Crawlability and robots policy.
- Image delivery and cache lifetime.
- Largest Contentful Paint.
- Mobile viewport behavior.
- Broken assets and redirects.

## 10. Ongoing deployment and rollback

After the initial connection:

- Push production changes to `main`.
- Use preview deployments for branches and pull requests.
- Confirm the deployment status in Vercel before announcing a release.
- Keep the previous successful deployment available for rollback.
- If a release is defective, promote the previous deployment in Vercel or revert the Git commit and push to `main`.
- Keep the canonical domain, sitemap, robots policy, and social preview URLs aligned after every domain change.

## Official references

- [Deploying Git repositories with Vercel](https://vercel.com/docs/git)
- [Deploying GitHub projects with Vercel](https://vercel.com/docs/git/vercel-for-github)
- [Setting up a custom domain](https://vercel.com/docs/domains/set-up-custom-domain)
- [Adding and configuring a custom domain](https://vercel.com/docs/domains/working-with-domains/add-a-domain)
- [Managing DNS records](https://vercel.com/docs/domains/managing-dns-records)
- [Working with SSL certificates](https://vercel.com/docs/domains/working-with-ssl)
- [Vercel project configuration](https://vercel.com/docs/project-configuration)
