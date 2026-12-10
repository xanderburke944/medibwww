# MediBurgh project audit

**Audit date:** 10 December 2026  
**Scope:** `index.html`, `public/index.html`, assets, FAQ source copy, SEO files, route manifest, project configuration, runtime behavior, typography, accessibility, responsive CSS, and publication state.

## Executive assessment

The page has a coherent dark obsidian, electric-blue, and liquid-chrome direction. Its HTML structure is valid, the source and `public/` copies are synchronized, the FAQ source matches the 15 integrated FAQ items, and the local logo and favicon assets resolve correctly.

The most important mistakes are outside the basic visual concept. The live site is still owner-only and returns `401` to unauthenticated visitors. The custom domain does not currently resolve. SEO metadata points to that unresolved custom domain, the social-preview image does not exist in the repository, and the inquiry form depends entirely on a visitor’s local email application. The page also uses too much low-contrast, very small monospace text for a healthcare-facing business site.

## Priority 1: fix before treating the site as public

### 1. The published site is not publicly accessible

**Evidence:** The latest publication receipt states `visibility: owner`, and an unauthenticated request to `https://mediburghsit-kxh6n8hc.manus.space/` returns HTTP `401`.

This conflicts with the project goal of a permanent landing page for prospective practices. Search engines, prospects, and social-preview crawlers cannot reliably access the page while it is owner-only.

**Correction:** Change the site visibility to public when ready. Do not change it merely to solve a design issue; it is a deliberate publication setting that must match the intended launch state.

### 2. The custom domain is unresolved

**Evidence:** Requests to `https://mediburgh.co.za/` and `https://www.mediburgh.co.za/` fail DNS resolution from the audit environment. The project TODO also records that the custom domain has not been connected.

The HTML, sitemap, robots file, structured data, and canonical tags all present `mediburgh.co.za` as the production site even though the live deployment is on a Manus hostname.

**Correction:** Connect the custom domain in hosting and verify both the apex and `www` behavior. Choose one canonical host, redirect the other to it, and use that same host everywhere.

### 3. SEO signals point to an unavailable canonical host

**Evidence:** `index.html:11`, `21`, `45`, `53`, and `sitemap.xml:3` use `https://mediburgh.co.za/`. `robots.txt:3` points crawlers to the same unresolved sitemap. The current published site is instead `https://mediburghsit-kxh6n8hc.manus.space` and is private.

This creates a compound SEO failure: the canonical URL is unavailable, the sitemap URL is unavailable, and the published page cannot be crawled. If the custom domain will not be connected immediately, the metadata should not claim it as the active canonical site.

**Correction:** After domain connection and public visibility, keep the custom domain as canonical. Until then, treat indexing as intentionally disabled or use the actual public host if that is the launch decision.

### 4. The referenced social-preview image is missing

**Evidence:** `index.html:22-27` and `31` reference `https://mediburgh.co.za/assets/mediburgh-branding-kit.jpg`. There is no `assets/mediburgh-branding-kit.jpg` or `public/assets/mediburgh-branding-kit.jpg` in the project.

Social cards will request a missing image. This is a confirmed asset-path error, not a typography preference.

**Correction:** Add the intended image at that exact path and mirror it into `public/assets/`, or change the Open Graph and Twitter image tags to an existing, tested image. Do not leave a speculative URL in production metadata.

### 5. The inquiry form is not a reliable submission system

**Evidence:** `index.html:627-633` has no form `action` or `method`. The handler at `706-718` cancels submission and redirects to a `mailto:` URL.

This fails when the visitor has no desktop mail client, uses a browser-only device, blocks mailto links, or has a long message that exceeds URL handling limits. The success message is written immediately before navigation, so visitors may never see it. There is no server-side receipt, delivery confirmation, spam protection, or fallback copy action.

**Correction:** Use a real HTTPS form endpoint or an approved form provider. Keep the email-client option only as a secondary fallback. Show a clear success state and a visible error state. The privacy warning is useful, but it does not replace a submission mechanism or a privacy notice.

### 6. Healthcare/privacy groundwork is missing

**Evidence:** Analytics are enabled in the Webdev project configuration, but the page has no privacy-policy link, analytics disclosure, terms link, or clear data-retention statement. The FAQ at `index.html:592-593` discusses confidentiality but is not a policy.

This is an operational and compliance gap for a South African healthcare-facing site, especially when the contact form collects a person’s name, organization, email address, and free-text message. The warning not to submit patient-identifiable information is good, but it does not address the site’s own handling of visitor data.

**Correction:** Add a privacy notice and an appropriate consent/disclosure path, and have the final wording reviewed for POPIA and the actual analytics/form provider setup.

## Typography and legibility defects

### 7. The page overuses micro-typography

The page repeatedly uses 9–13px monospace text for information users may need to read. Examples include `index.html:172`, `183`, `190-202`, `232-243`, `256`, `259`, `268`, `271`, `278-280`, `288`, `294`, and `312-321`.

The monospace treatment works well as a restrained interface accent. It becomes a problem when it is used for operational explanations, form notes, status context, labels, and supporting copy across nearly every section. On mobile, this creates a dense technical texture and reduces comprehension.

**Recommended type scale:**

- Body copy: 16–18px with 1.55–1.7 line-height.
- Supporting copy: 14–15px with 1.55–1.7 line-height.
- Metadata and labels: 11–12px minimum, with reduced tracking.
- Avoid 9–10px text except for purely decorative or non-essential interface chrome.

### 8. Several meaningful text colors are too dim

The following colors are used for meaningful text on dark backgrounds and fall below or near common WCAG AA contrast expectations for normal text:

- `#55636E` placeholder text at `index.html:317`.
- `#586670` ledger indices at `197`.
- `#61707C` ledger descriptions at `199`.
- `#5E6B76` interface footer at `202`.
- `#65727D` hero note utility text at `180`.
- `#63727C` loop tags at `271`.

Some of these are small text, which makes the contrast problem more serious. The cyan accent should not be the only way to recover meaning from the interface.

**Correction:** Raise muted text colors until normal text reaches at least 4.5:1 where practical. Keep lower-contrast values for borders, decorative marks, and non-essential texture only.

### 9. Tracking and line-height are too aggressive at small sizes

The page combines small uppercase text with wide tracking, for example `11px` labels with `.14em` tracking at `172` and `220`, plus `9–10px` statuses with tight `line-height: 1` at `192`, `200`, and related rules.

This produces a visually technical style but makes words look fragmented. Tight line-height also leaves little tolerance for fallback fonts, browser zoom, or translated text.

**Correction:** Use less tracking at small sizes, set small labels to at least `1.2–1.35` line-height, and reserve extreme tracking for short decorative tags.

### 10. The headline system is visually strong but too compressed

`h1` uses `letter-spacing: -.055em` at `175`, a `line-height: .99` at `176`, and a size ranging up to `94px`. Section headings inherit the same negative tracking. This gives the page a dense display look, but it can close counters and make long phrases harder to scan.

The chrome gradient on the emphasized phrase adds another visual layer. If every major section uses similarly tight display typography, hierarchy becomes dependent on size rather than a clear type system.

**Correction:** Reduce negative tracking to approximately `-.025em` to `-.04em` for headings, use around `1.02–1.08` line-height for large display text, and reserve the chrome gradient for one or two strategic emphasis points.

### 11. Reading widths are broad for the selected font sizes

The hero paragraph allows `640px` at `178`, the authority paragraph allows `575px` at `275`, and FAQ answers allow `560px` at `299`. At 13–16px, some of these lines can become long and visually flat.

**Correction:** Keep explanatory copy closer to a 55–75 character line length, especially FAQ answers. Increase FAQ answer text to 14–15px if the layout permits.

### 12. External font loading is a performance and consistency risk

`index.html:34-36` loads Inter and Montserrat from Google Fonts. `display=swap` helps, but the page still depends on an external stylesheet and uses fallback fonts with different metrics. This can create a visible layout shift and changes the intended wordmark and heading proportions in privacy-restricted or offline environments.

**Correction:** Either self-host the approved font files or deliberately design the fallback stack so it has similar metrics. Test the page with Google Fonts blocked.

## Responsive and interaction issues

### 13. The mobile reveal effect fails without JavaScript

`.reveal` starts at `opacity: 0` in `331`, and visibility is added only by `IntersectionObserver` at `720-721`. If JavaScript is disabled or the API is unavailable, major content remains invisible.

**Correction:** Make content visible by default. Add an enhancement class such as `js` to the document only when JavaScript is available, then apply the reveal hiding rule under that class.

### 14. Reduced-motion users still receive smooth scrolling

The reduced-motion CSS at `398-402` disables CSS smooth scrolling, but JavaScript explicitly calls `window.scrollTo({ behavior: 'smooth' })` at `683`, `697`, and `703`.

**Correction:** Detect `prefers-reduced-motion: reduce` in JavaScript and use `behavior: 'auto'` for those users.

### 15. The mobile navigation is only partially managed for keyboard users

The navigation opens and closes correctly for the primary click path, and Escape restores focus at `659-677`. However, there is no focus transfer into the opened menu, no focus containment, and no outside-click handling. Keyboard users can continue tabbing into page content while the menu is visually open.

**Correction:** Move focus to the first menu link when opened, restore it to the toggle when closed, close on outside click and route selection, and manage focus or use a simpler disclosure pattern that does not create a separate overlay state.

### 16. Intermediate viewport behavior needs explicit testing

The main grids use minimum columns of `360px` in the hero at `171` and `420px` in the contact section at `302`, while the major collapse happens at `900px`. Widths around 901px and tablet landscape widths should be tested because the layout may feel cramped before the breakpoint activates.

**Correction:** Test at 320, 375, 414, 640, 768, 900, 1024, and 1280px, plus 200% browser zoom. Verify the hero, contact form, long CTA labels, FAQ summaries, and mobile navigation.

## Content and brand consistency issues

### 17. The page uses multiple names for the same first-step offer

The primary CTA says “Request a revenue control review” at `434`. The FAQ says “Revenue Control Snapshot” at `597` and `617`. Those may be different offers, but the page does not explain the distinction.

**Correction:** Choose one offer name or define the relationship clearly. A visitor should know whether a review and a snapshot are the same first step.

### 18. The hero eyebrow is too generic for the business

“Digital products, built with precision” at `430` sounds like a general software studio. The page is otherwise positioned around South African medical practice billing, reconciliation, and operational control.

**Correction:** Replace the eyebrow with a category signal that supports the headline, such as “Revenue control for South African medical practices,” unless the broader software-studio positioning is intentional.

### 19. The interface graphic implies live data without saying it is illustrative

The hero includes “Live operating view,” “System clear,” “Today / 14:32 SAST,” and “dashboard updated” at `447-456`. The page is a static landing page, so these phrases can imply a real connected system or current operational data.

**Correction:** Label the panel “Illustrative operating view” or otherwise make clear that it is a product concept/example. Avoid invented real-time timestamps unless the graphic is actually connected to live data.

### 20. Proof claims need evidence or qualification

The trust band claims “15+ years” and “200+ practices” at `464-466`. These may be true, but the page supplies no context, date, source, or qualification. The claims should be supportable before public launch.

**Correction:** Add a short qualifier such as “experience across” or a dated basis for the figures, and keep supporting evidence available for sales conversations.

### 21. The copy assumes industry knowledge without defining key terms

“PMB” appears at `452` without explanation. “Medical aid response,” “billing leakage,” and “remittance” are appropriate for the target audience but should be explained or supported for practice owners who are not billing specialists.

**Correction:** Expand PMB on first use or add a short explanatory cue. Keep specialist language where it signals expertise, but do not make the value proposition depend on unexplained acronyms.

### 22. The `www` domain link conflicts with the canonical domain

The contact section links to `https://www.mediburgh.co.za` at `626`, while the canonical, JSON-LD, sitemap, and robots file use the non-`www` host. Both hosts currently fail DNS resolution.

**Correction:** Use one canonical host throughout and redirect the alternate host after domain connection.

## Maintainability and code hygiene

### 23. Source and publication copies can drift

`index.html` and `public/index.html` are currently byte-identical, as are the duplicated asset and SEO files. This is good for the current snapshot, but the project has two manually maintained page trees and no build step to guarantee synchronization.

**Correction:** Make one source authoritative and copy it through a documented command, or move the page into a build process that emits `public/`. Add a parity check before publishing.

### 24. The stylesheet contains dormant selectors

Confirmed unused or currently dormant selectors include `.hero-note`, `.pulse`, `.button.text`, `.mono`, and `.sr-only`. The audit also found state selectors such as `.open`, `.scrolled`, and `.visible` that are intentionally applied by JavaScript.

**Correction:** Remove unused utilities or document them as reserved components. Do not remove the JavaScript state selectors.

### 25. Inline transition delays weaken the design system

Several elements use inline `style="transition-delay:..."`, for example at `443`, `464-466`, and `544`. This is not a functional bug, but it scatters motion rules through markup.

**Correction:** Use modifier classes or data attributes for reveal delays. This makes the motion system easier to change and easier to disable consistently.

### 26. The route title disagrees with the document title

`manus-routes.json:3` uses “MediBurgh — Revenue Intelligence.” The document title at `33` and the Open Graph/Twitter titles at `19` and `29` use “MediBurgh — Revenue intelligence with accountability.”

**Correction:** Choose one title and use it in the route manifest, document title, social metadata, and any project description where appropriate.

## What is already correct

- The page has one `h1` and a sensible `h2`/`h3` hierarchy.
- There are no duplicate HTML IDs.
- The FAQ source contains 15 questions and the page contains 15 corresponding `<summary>` elements.
- `index.html` and `public/index.html` are synchronized in the current commit.
- The local logo, favicon, and route manifest return successfully from the local runtime.
- The configured project logo URL resolves and its downloaded bytes match the checked-in primary logo asset.
- Buttons have explicit `type` attributes.
- The FAQ uses native `<details>` and `<summary>` elements, which is a good accessible foundation.
- A reduced-motion CSS rule exists; it needs to be connected to the JavaScript scroll behavior as well.

## Recommended correction order

1. Decide the launch host and visibility, then connect the domain and align canonical, sitemap, robots, JSON-LD, social URLs, and contact links.
2. Fix or remove the missing social-preview image.
3. Replace the mailto-only form with a reliable submission path and add privacy/analytics disclosure.
4. Correct the no-JavaScript reveal behavior and reduced-motion JavaScript behavior.
5. Raise contrast and increase the smallest meaningful text sizes.
6. Simplify the typography system and reduce display tracking.
7. Clarify the first-step offer name, generic hero eyebrow, illustrative interface state, proof claims, and PMB terminology.
8. Improve mobile navigation focus management and test the specified viewport widths and zoom levels.
9. Remove dormant CSS and formalize source-to-public synchronization.
