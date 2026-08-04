# Selenium WebDriver Ruby BDD Suite

A behaviour-driven end-to-end test suite for [paulyardley.com](https://paulyardley.com) built with **Ruby**, **Selenium WebDriver**, **Cucumber**, **Capybara** and **RSpec**. It is a direct port of the [`playwright-bdd-suite`](../playwright-bdd-suite) project.

---

## Prerequisites

| Tool                    | Version | Notes                                                |
| ----------------------- | ------- | ---------------------------------------------------- |
| Ruby                    | 3.0+    | Use `rbenv`, `rvm` or the RubyInstaller              |
| Bundler                 | 2.4+    | `gem install bundler`                                |
| Chrome / Firefox / Edge | recent  | Selenium Manager downloads the drivers automatically |
| ffmpeg                  | recent  | Only needed for Demo mode video recording (`DEMO_RECORD=true`); install via `winget install ffmpeg` or a static build added to `PATH`. Windows builds already include the `gdigrab` screen-capture input used here. |

The application under test runs on `http://localhost:4321` — ensure the dev server is started before running tests.

---

## Setup

```bash
# 1. Clone
git clone <repo-url>
cd SelenuimWebdriver_Ruby

# 2. Install gems
bundle install
```

---

## Project Structure

```
SelenuimWebdriver_Ruby/
├── features/                      # Gherkin .feature files (identical to the Playwright suite)
│   ├── about.feature
│   ├── accessibility.feature
│   ├── blog.feature
│   ├── contact.feature
│   ├── footer.feature
│   ├── header.feature
│   ├── home.feature
│   ├── portfolio.feature
│   ├── resume.feature
│   ├── skills.feature
│   ├── step_definitions/          # Step definition files
│   │   ├── accessibility_steps.rb # axe-core WCAG audit assertion
│   │   ├── common_steps.rb        # Navigation & generic steps
│   │   ├── contact_steps.rb       # Contact-form validation steps
│   │   ├── footer_steps.rb        # Footer link assertions
│   │   ├── header_steps.rb        # Header/nav assertions + theme check
│   │   ├── home_steps.rb          # Home CTA link assertions
│   │   └── resume_steps.rb        # PDF download assertions
│   └── support/
│       ├── env.rb                 # Capybara + Selenium configuration
│       ├── hooks.rb               # Per-scenario state & screenshot-on-failure
│       ├── demo.rb                # Demo mode: chapter cards & element highlighting
│       └── video.rb               # Demo mode: per-scenario video recording (ffmpeg/gdigrab)
├── downloads/                     # Runtime download folder (git-ignored)
├── reports/screenshots/           # Failure screenshots (git-ignored)
├── cucumber.yml                   # Named profiles (smoke, regression, per-tag)
├── .rspec                         # RSpec formatter config
└── Gemfile
```

---

## Running Tests

### Run everything

```bash
bundle exec cucumber
```

### Run by tag (via `cucumber.yml` profiles)

```bash
bundle exec cucumber -p smoke
bundle exec cucumber -p regression
bundle exec cucumber -p contact
bundle exec cucumber -p header
bundle exec cucumber -p footer
bundle exec cucumber -p home
bundle exec cucumber -p blog
bundle exec cucumber -p portfolio
bundle exec cucumber -p resume
bundle exec cucumber -p about
bundle exec cucumber -p skills
bundle exec cucumber -p theme
bundle exec cucumber -p accessibility
```

Or using raw tag expressions:

```bash
bundle exec cucumber --tags "@smoke and not @theme"
bundle exec cucumber --tags "@contact-links"
```

### Run a specific feature / line

```bash
bundle exec cucumber features/resume.feature
bundle exec cucumber features/contact.feature:10
```

### Run in a different browser

The browser is selected via the `BROWSER` environment variable:

```bash
BROWSER=chrome  bundle exec cucumber        # default
BROWSER=firefox bundle exec cucumber
BROWSER=edge    bundle exec cucumber
```

### Run in headed mode (visible browser)

```bash
HEADLESS=false bundle exec cucumber -p smoke
```

### Run with mobile emulation (Chrome)

```bash
MOBILE=true bundle exec cucumber -p header
```

### Run in Demo mode

```powershell
$env:DEMO='true'; $env:HEADLESS='false'; bundle exec cucumber -p smoke
```

Demo mode is for screen recording / screen-sharing a run. It is a no-op (zero behavioural or performance impact) unless `DEMO=true`, and is best combined with `HEADLESS=false` so there's something visible to record:

- Shows a full-screen title card at the start of each scenario with the feature and scenario name.
- Highlights each element (red outline for actions, teal for assertions) just before it's interacted with.

See [`features/support/demo.rb`](features/support/demo.rb).

#### Video recording

Add `DEMO_RECORD=true` on top of `DEMO=true` to also save an `.mp4` per scenario:

```powershell
$env:DEMO='true'; $env:DEMO_RECORD='true'; $env:HEADLESS='false'; bundle exec cucumber -p smoke
```

This screen-captures the browser window via ffmpeg's `gdigrab` input (Windows only) for the duration of each scenario, using Selenium's own window position/size so the capture region always matches the browser window exactly — no window-title matching involved. Videos are saved to `reports/videos/` (git-ignored), named after the scenario, regardless of pass/fail. Scenario Outline examples get an `_ExampleN` suffix (`_Example1`, `_Example2`, …) matching their row position in the `Examples:` table, so each row's video is distinguishable. Requires ffmpeg on `PATH` (see Prerequisites) and a real, visible display (`HEADLESS=false`) — if ffmpeg isn't found, recording is disabled for the run with a single warning rather than failing the suite. See [`features/support/video.rb`](features/support/video.rb).

### Override the base URL

```bash
BASE_URL=https://paulyardley.com bundle exec cucumber -p smoke
```

### Change the browser window size

The window size isn't an environment variable — it's set directly in [`features/support/env.rb`](features/support/env.rb) via the `--window-size` Chrome/Edge argument (defaults to `1440,1000`). Edit the `add_argument('--window-size=...')` line in the `:selenium_chrome` ([env.rb:29](features/support/env.rb#L29)) and/or `:selenium_edge` ([env.rb:61](features/support/env.rb#L61)) driver blocks to change it. Firefox has no equivalent argument; resize via `options.add_argument('-width')`/`-height` if needed.

---

## Environment Variables

| Variable   | Default                 | Purpose                                  |
| ---------- | ----------------------- | ---------------------------------------- |
| `BASE_URL` | `http://localhost:4321` | Target application URL                   |
| `BROWSER`  | `chrome`                | `chrome`, `firefox` or `edge`            |
| `HEADLESS` | `true`                  | Set `false` to see the browser           |
| `MOBILE`   | `false`                 | Set `true` to emulate a Pixel 5 viewport |
| `DEMO`     | `false`                 | Set `true` for chapter cards + element highlighting (for screen recording) |
| `DEMO_RECORD` | `false`              | With `DEMO=true`, also record each scenario to `reports/videos/*.mp4` via ffmpeg |

---

## Tags Reference

| Tag              | Scope                     | Features                               |
| ---------------- | ------------------------- | -------------------------------------- |
| `@smoke`         | Quick sanity checks       | All features except contact validation |
| `@regression`    | Thorough validation       | Contact form field validation          |
| `@contact`       | Contact page tests        | Form validation, email, social links   |
| `@contact-links` | Contact page social links | LinkedIn, GitHub links on contact page |
| `@header`        | Header navigation         | All header nav links                   |
| `@footer`        | Footer navigation         | All footer nav links                   |
| `@home`          | Home page                 | CTA links across sections              |
| `@blog`          | Blog page                 | Article link verification              |
| `@portfolio`     | Portfolio page            | Project link verification              |
| `@resume`        | Resume page               | PDF download                           |
| `@about`         | About page                | Page loads with correct heading        |
| `@skills`        | Skills page               | Page loads with correct heading        |
| `@theme`         | Theme/dark mode           | Light mode default verification        |
| `@accessibility` | Accessibility audits      | WCAG 2.0/2.1 AA scan of every page      |

---

## Techniques & Patterns Used

### Behaviour-Driven Development (BDD)

- **Gherkin syntax** — Features reused verbatim from the Playwright suite (`Feature`, `Scenario`, `Scenario Outline`, `Background`, `Given`/`When`/`Then`, `Examples`).
- **Cucumber-Ruby** — Parses the same `.feature` files and dispatches to Ruby step definitions in [`features/step_definitions/`](features/step_definitions).
- **User story descriptions** — Each feature retains the `As a… I want… So that…` format for stakeholder readability.

### Capybara + Selenium WebDriver

- **Semantic locators** — [`find_field`](features/step_definitions/contact_steps.rb:6), [`find(:link, name)`](features/step_definitions/footer_steps.rb:3) and [`click_button`](features/step_definitions/contact_steps.rb:62) prefer accessible names/labels over brittle CSS selectors.
- **Auto-retrying matchers** — Capybara's `have_css`, `have_current_path`, and implicit waits replicate Playwright's web-first assertions.
- **Cross-browser support** — Chrome, Firefox and Edge drivers are registered in [`features/support/env.rb`](features/support/env.rb) and selected via the `BROWSER` env var. Selenium Manager (built into `selenium-webdriver` 4.11+) auto-downloads the matching driver binaries.
- **Mobile emulation** — Chrome `add_emulation(device_name: 'Pixel 5')` mirrors Playwright's `Mobile Chrome` project.
- **Download handling** — Chrome prefs pipe PDF downloads to the local [`downloads/`](downloads) folder; the resume step polls for completion and asserts the filename and non-zero file size.
- **Screenshot on failure** — [`features/support/hooks.rb`](features/support/hooks.rb) saves PNGs to `reports/screenshots/` for post-mortem debugging.

### Accessibility Audits (axe-core)

- **[`axe-core-rspec`](https://github.com/dequelabs/axe-core-gems)** — Deque's official Ruby wrapper around `axe-core`, the same rule engine behind Lighthouse's accessibility audits and `@axe-core/playwright`. It ships a `be_axe_clean` RSpec matcher.
- **[`features/step_definitions/accessibility_steps.rb`](features/step_definitions/accessibility_steps.rb)** — a single generic step, `Then('the page has no accessibility violations')`, that runs `expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21aa)` against whatever page Capybara is currently on. Because `page` is the live Capybara/Selenium session, the check can run at any point in a scenario (post-login, mid-flow, after a validation error), not just on page load.
- **[`features/accessibility.feature`](features/accessibility.feature)** — a `Scenario Outline` that visits every page on the site and asserts it has no WCAG 2.0 A/AA or 2.1 AA violations, plus three scenarios that audit dynamic/interactive states rather than just cold page loads: contact-form validation errors (after submitting an empty form), dark mode (after clicking the theme toggle), and the mobile navigation menu (after opening the hamburger menu — needs `MOBILE=true` to actually trigger the mobile layout, otherwise it re-checks the desktop baseline). Run it on its own with `bundle exec cucumber -p accessibility`, or `MOBILE=true bundle exec cucumber -p accessibility` to also exercise the mobile menu state.
- **Wiring** — `require 'axe-rspec'` in [`env.rb`](features/support/env.rb) loads the matcher, and `World(Axe::Matchers)` makes `be_axe_clean` resolve to the real matcher inside Cucumber step definitions rather than falling through to RSpec's dynamic `be_*` predicate matcher.
- **Reading a failure** — each violation reports the rule (e.g. `color-contrast`), every offending CSS selector/HTML snippet, and a fix suggestion with the actual vs. required values, so failures are actionable without cross-referencing external docs.

<details>
<summary>Chaining additional clauses</summary>

`be_axe_clean` supports the same chainable clauses as the Playwright/`AxeBuilder` equivalent:

```ruby
expect(page).to be_axe_clean
  .according_to(:wcag2a, :wcag2aa, :wcag21aa)
  .within('.main')
  .excluding('#third-party-widget')
  .skipping('color-contrast')
```

`.within` / `.excluding` scope the scan to (or away from) a CSS selector, and `.skipping` ignores specific rule IDs — useful for provisionally silencing a known, tracked issue without disabling the whole audit.
</details>

### Test State Isolation

- **Per-scenario instance variables** — `@field_context` and `@last_download` replace the Playwright `fieldContext` / `lastDownload` fixtures. A `Before` hook clears them so parallel/sequential scenarios stay independent.
- **`Capybara.reset_sessions!`** — Called in an `After` hook so cookies, local storage and navigation state never leak between scenarios.

### Form Validation Testing

- **Native browser validation** — `page.execute_script('return arguments[0].validationMessage;', element)` extracts the same `HTMLInputElement.validationMessage` used by the Playwright suite.
- **Application-level errors** — The `#name-error`, `#email-error`, `#subject-error`, `#message-error` containers are checked first; if empty the step falls back to native validation.
- **Regex pattern matching** — Error values that look like regex (`/pattern/`, or unwrapped strings starting with `^`) are compiled with `Regexp.new` to cope with cross-browser differences (e.g. "fill in" vs "fill out").
- **XSS & injection testing** — Dangerous characters (`<script>`, `{}`, `\\`) are rejected.
- **Internationalisation** — Accented inputs (François, L'Hôtel-résumé) are exercised via the same Examples tables.

### Test Organisation

- **Tag-based filtering** — `@smoke` for quick CI gates, `@regression` for full validation, page-specific tags for targeted debugging.
- **Named profiles** — `cucumber.yml` exposes convenient profile aliases (`-p smoke`, `-p contact`, …).
- **Background blocks** — Shared `Given` navigation defined once per feature.
- **Scenario Outlines with Examples** — Data-driven form-validation scenarios.

### CI/CD

- Any Ruby-capable CI (GitHub Actions, GitLab CI, CircleCI) can run the suite with:

  ```yaml
  - run: bundle install
  - run: bundle exec cucumber -p smoke
  ```

  Failure screenshots are available as `reports/screenshots/*.png`.

---

## Mapping from Playwright to Ruby

| Playwright                                   | Ruby / Capybara equivalent                                          |
| -------------------------------------------- | ------------------------------------------------------------------- |
| `page.goto('/about')`                        | `visit('/about')`                                                   |
| `page.getByLabel('Name').fill('Paul')`       | `fill_in('Name', with: 'Paul')`                                     |
| `page.getByRole('link', { name })`           | `find(:link, name)`                                                 |
| `page.getByRole('button', { name }).click()` | `click_button(name)`                                                |
| `expect(loc).toHaveAttribute('href', url)`   | `expect(loc[:href]).to eq(url)`                                     |
| `expect(page).toHaveURL(regex)`              | `expect(page).to have_current_path(regex)`                          |
| `page.waitForEvent('download')`              | Poll `Dir.children(DOWNLOAD_DIR)` for the new file                  |
| `el.evaluate(e => e.validationMessage)`      | `page.execute_script('return arguments[0].validationMessage;', el)` |
| `test.extend({ fieldContext })` fixture      | `@field_context` instance var + `Before` hook reset                 |
| `playwright.config.ts` projects              | `BROWSER` / `MOBILE` env vars + driver registrations                |

---

## License

ISC
