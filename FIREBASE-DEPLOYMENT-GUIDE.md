# Publish MediBurgh to Firebase Hosting

This project is configured to deploy the static site from `public/` to Firebase Hosting project `mediburghweb`.

## Project details

- Firebase project: `mediburghweb`
- Hosting URL: `https://mediburghweb.web.app`
- Hosting directory: `public`
- Firebase config: `firebase.json`
- Project binding: `.firebaserc`

## 1. Authenticate Firebase CLI

From the repository root, sign in with a Google account that has access to the `mediburghweb` Firebase project:

```bash
npx firebase-tools login
```

Confirm that the project is visible:

```bash
npx firebase-tools projects:list
npx firebase-tools use mediburghweb
```

If the project is not listed, ask a Firebase project owner to grant your account an appropriate IAM role, such as Firebase Hosting Admin or Editor.

## 2. Validate the local configuration

Confirm that `.firebaserc` points to the correct project and that Hosting serves `public/`:

```bash
cat .firebaserc
python3 -m json.tool firebase.json >/dev/null
find public -maxdepth 2 -type f -print
```

The expected project binding is:

```json
{
  "projects": {
    "default": "mediburghweb"
  }
}
```

Do not deploy if `.firebaserc` points to a different project.

## 3. Preview the build locally

Start the Firebase Hosting emulator:

```bash
npx firebase-tools emulators:start --only hosting --project mediburghweb
```

The emulator normally serves Hosting at `http://127.0.0.1:5000`. In a second terminal, test the build:

```bash
curl -I http://127.0.0.1:5000/
curl -I http://127.0.0.1:5000/assets/mediburgh-primary-logo-transparent.webp
curl http://127.0.0.1:5000/robots.txt
curl http://127.0.0.1:5000/sitemap.xml
```

The current Hosting configuration includes:

- Clean URLs without a trailing slash.
- A rewrite fallback to `/index.html` for routes that do not map to a file.
- One-day asset caching with stale-while-revalidate.
- Revalidation for HTML, XML, and text files.
- `X-Content-Type-Options: nosniff`.
- `X-Frame-Options: DENY`.
- `Referrer-Policy: strict-origin-when-cross-origin`.
- A restrictive `Permissions-Policy` for camera, microphone, and geolocation.

Test the rewrite fallback with an extensionless route:

```bash
curl -i http://127.0.0.1:5000/test-route
```

The response should be HTTP `200` and contain the MediBurgh page. Stop the emulator with `Ctrl-C`.

## 4. Deploy to Firebase Hosting

Publish only the Hosting site:

```bash
npx firebase-tools deploy --only hosting --project mediburghweb
```

The command prints the Hosting URL after a successful release. The deployment uses the committed `public/` directory and `firebase.json` settings.

For a preview channel instead of the live site, use:

```bash
npx firebase-tools hosting:channel:deploy preview --project mediburghweb
```

Preview channels are useful for review. They do not replace the live Hosting release.

## 5. Verify the live deployment

Run these checks after deployment:

```bash
curl -sSIL https://mediburghweb.web.app/
curl -sSIL https://mediburghweb.web.app/robots.txt
curl -sSIL https://mediburghweb.web.app/sitemap.xml
curl -sSIL https://mediburghweb.web.app/assets/mediburgh-primary-logo-transparent.webp
```

Confirm that:

- The homepage returns HTTP `200`.
- The page title contains `MediBurgh`.
- The logo and favicon return HTTP `200`.
- `robots.txt` references the intended sitemap.
- `sitemap.xml` contains the intended canonical homepage.
- The page contains the final canonical URL.
- The security headers are present.
- The asset cache header is present.

The page source can be checked with:

```bash
curl -sS https://mediburghweb.web.app/ | grep -Eio '<title>[^<]+|canonical[^>]+|MediBurgh' | head -n 20
```

## 6. Connect a custom domain

In the Firebase console:

1. Open the `mediburghweb` project.
2. Open **Hosting**.
3. Select **Add custom domain**.
4. Enter the domain you control.
5. Add the DNS records Firebase provides at the domain registrar.
6. Wait for DNS verification and SSL provisioning.
7. Test the custom domain over HTTPS.

After the final domain is active, update the canonical URL, sitemap, robots file, Open Graph URLs, Twitter image URL, and JSON-LD URLs in `index.html` and `public/index.html`. Push those changes before the next Hosting deployment.

## 7. Roll back a release

List Hosting releases:

```bash
npx firebase-tools hosting:releases:list --project mediburghweb
```

Use the Firebase console to select a previous release and roll back. For source-controlled rollback, revert the problematic Git commit and deploy again:

```bash
git revert <commit-sha>
git push origin main
git push github main
npx firebase-tools deploy --only hosting --project mediburghweb
```

## Main deployment command

After authentication and local checks, the production publishing command is:

```bash
npx firebase-tools deploy --only hosting --project mediburghweb
```
