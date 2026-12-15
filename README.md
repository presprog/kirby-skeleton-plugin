![Kirby Skeleton Plugin](.github/banner.png)

# Kirby Skeleton Plugin

A minimal starting point for plugins that support Kirby 5 and 6. The starter registers an empty plugin with Kirby and autoloads PHP classes via Composer.

## Prerequisites

The runtime minimums are Kirby 5 and PHP 8.4. For local development with Kirby 5, use PHP 8.4.1 or newer on the 8.4 or 8.5 series, Composer 2 and CPX 2.1.0. PHPUnit 13.5.2 requires at least PHP 8.4.1.

Install CPX once and add the directory from `composer global config bin-dir --absolute` to your `PATH`.

```sh
composer global require cpx/cpx:2.1.0
```

## Create a plugin

Use [this GitHub template](https://github.com/presprog/kirby-skeleton-plugin/generate) and clone your new repository. For example, `presprog/kirby-reading-time-plugin` would use `presprog/reading-time` as its Kirby ID, `reading-time` as its installer directory and `PresProg\ReadingTime\ReadingTime` as its starter class.

1. In `composer.json`, change the package name, description, `extra.installer-name` and both PSR-4 namespaces.
2. Rename `classes/Skeleton.php`, its class and its namespace. Keep the filename and class name identical.
3. Set the Kirby plugin ID in `index.php` and update the test namespaces, class import and plugin ID assertions in `tests/`.
4. Replace this README with the new plugin's requirements, usage and installation instructions. Update the author, license and private reporting details for your project as needed.
5. Run `composer install` and `composer check` from the plugin root.

In a Codex session opened in the plugin checkout, use the bundled [`kirby-plugin-init`](.agents/skills/kirby-plugin-init/SKILL.md) skill to apply your plugin identity and generate a README.

## Local development

| Command | What it runs |
| --- | --- |
| `composer check` | Strict Composer validation, Mago format check and lint, PHPStan level 8, and PHPUnit |
| `composer fix` | Safe Mago lint fixes followed by formatting |
| `composer test` | PHPUnit with randomized test order |
| `composer test -- --filter testRegistersThePlugin` | A single test selected by name |

CPX runs exact tool versions. The PHPStan launcher loads the pinned PHPUnit and PHPStan packages into the same CPX sandbox so PHPStan can analyze the test classes. When updating PHPUnit, update both its version in `composer.json` and its version in `tests/phpstan.php`.

Ordinary unit tests can extend PHPUnit's `TestCase`. For tests that need Kirby, extend `KirbyTestCase` to get an isolated app and plugin registration for each test.

## CI and releases

Every plugin created from this template gets its own GitHub Actions workflows and release scripts. The test workflow runs `composer check` on pull requests and pushes to `main`. It covers Kirby 5 on PHP 8.4 and 8.5, plus Kirby 6 on PHP 8.4, 8.5, and 8.6. Each pair runs with both lowest stable and latest compatible dependencies. Kirby 6 jobs select that major in their CI checkout. When a plugin changes its supported PHP versions, update its `composer.json`, the matrix in `.github/workflows/tests.yml`, and the build version in `.github/workflows/release.yml`. Build the ZIP on the lowest supported PHP version so its bundled dependencies work there.

A pushed version tag such as `v1.2.0` tests the tagged commit, builds its ZIP, and publishes a GitHub release with generated release notes. The packaging script exports committed files, honors `.gitattributes` export exclusions, and installs the runtime dependencies in the export. Keep compiled Panel assets committed and included in that export.

Preview the release ZIP locally from the plugin root with the lowest supported PHP version, Composer, Bash, `jq`, `zip`, and `unzip` available.

```sh
bash .github/scripts/package-kirby-plugin.sh . HEAD v1.2.0 /tmp/kirby-release
```

For a manual installation, use the ZIP attached to the GitHub release. Extract its top-level plugin directory into your site's `site/plugins/`. The release asset includes the Composer autoloader and runtime dependencies. GitHub's automatic source archives omit them.

## License

MIT License Copyright © 2026 Present Progressive

<img src=".github/logo.svg?raw=true" width="200" height="43" alt="Present Progressive">

Made by [Present Progressive](https://presentprogressive.de) for the Kirby community.
