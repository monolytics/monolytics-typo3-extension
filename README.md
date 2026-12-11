# Monolytics – Session Replay & Surveys

<!-- profile:intro -->

See how visitors use your website and ask them why. Session replay and website
surveys, free to start.

Watch session recordings of real visits to find where people get stuck, then ask
them a short website survey to hear what got in the way.

- **See where visitors get stuck.** Replay a visit to see the pages a visitor
  opened, what they clicked and where they left.
- **Ask visitors what got in the way.** Show a short survey on your site. The
  answers arrive in Monolytics, and you can export them as a CSV file.
- **Read each answer in context.** Review each survey answer with the session
  context available for it.

<!-- /profile:intro -->

For the install guide, visit
[monolytics.app/integrations/typo3](https://monolytics.app/integrations/typo3/).

## Requirements

- TYPO3 13.4 LTS or TYPO3 14.3 LTS, with PHP 8.2 or later.
- A Monolytics account at [monolytics.app](https://monolytics.app). The
  tracker loads from `https://cloud.monolytics.app/tracker.js`.

## Installation

Install the extension with Composer:

```bash
composer require monolytics/typo3-monolytics
```

## Configuration

1. In your Monolytics dashboard, add your site and open its install code.
2. Copy the value after `domainCode`.
3. In TYPO3, open Site Management → Sites (Sites → Setup in TYPO3 14), edit
   your site and add the site set "Monolytics – Session Replay & Surveys".
4. Open Site Management → Settings (in TYPO3 14, the site's settings in
   Sites → Setup), paste the domain code under Monolytics and save.

The extension adds the tracker to the frontend pages of each site whose
settings hold a domain code, not to the TYPO3 backend. While the domain code is
empty, it adds nothing.

## Cookie consent

If your visitors must agree before tracking, turn on "Wait for cookie consent"
in the site settings. The tracker then loads but records nothing until your
cookie banner turns recording on. See
[how to connect your banner](https://monolytics.app/cookie-consent/).

## FAQ

<!-- profile:faq -->

### Do I need a Monolytics account?

Yes. Monolytics is a hosted service, so you need a Monolytics account. You can
create one for free.

### Where do I watch the recordings?

In Monolytics, the hosted service. Open Monolytics for your site and choose a
visit to replay it.

### How do I show a survey to my visitors?

Create a survey in Monolytics for your connected site and start it. The
Monolytics tracker on your public pages shows it to visitors, and their answers
appear in the survey results in Monolytics. You do not add survey code to your
site.
<!-- /profile:faq -->

## Maintainers

- Monolytics - [monolytics.app](https://monolytics.app)
