---
name: kirby-plugin-init
description: Initialize a new PHP plugin created from the Present Progressive Kirby skeleton. Derive and apply its Composer package, Kirby plugin ID, installer directory, PHP namespace, starter class, and README. Use when personalizing a new skeleton checkout or completing its initial rename.
---

# Initialize a Kirby plugin

Inspect `composer.json`, `index.php`, the starter class, `tests/`, and `README.md` first. The lean starter uses `presprog/kirby-skeleton-plugin`, `presprog/skeleton`, `skeleton`, and `PresProg\Skeleton\Skeleton`. Treat an established identity as a public API. If it already matches the requested identity, check for leftover placeholders and keep the existing documentation. Changing a different existing identity requires an explicit rename request.

## Derive the identity

Run [scripts/identity.py](scripts/identity.py) with the requested Composer package to preview the proposed values. It reads no project files and writes only to stdout.

```sh
python3 /path/to/kirby-plugin-init/scripts/identity.py presprog/kirby-reading-time-plugin
```

The result includes `presprog/reading-time`, installer directory `reading-time`, namespace `PresProg\ReadingTime`, class `ReadingTime`, and title `Reading Time`. The name loses one leading `kirby-` and one trailing `-plugin`. Pass `--plugin-id`, `--installer-name`, `--namespace`, `--class-name`, `--title`, or `--description` for explicit overrides. A namespace override also supplies the default class from its final segment. The installer directory and plugin ID can be overridden independently.

## Apply and verify

1. Update `name`, `description`, `extra.installer-name`, and both PSR-4 keys in `composer.json`. Keep the `classes/` and `tests/` paths and unrelated metadata. Check for a collision with any pre-existing PSR-4 key or destination class file before moving anything.
2. Replace the ID in `index.php`. Rename the starter class and its file together. Update `use` statements, PHP/test namespaces, and ID assertions throughout the actual sources. The lean skeleton also has a namespaced function in `tests/bootstrap.php`. If the checkout already has Panel or config code, update linked registrations, option prefixes, translation keys, and committed bundles where relevant.
3. Run the helper with `--format readme` and the same overrides to render [assets/README.template.md](assets/README.template.md). Replace the generic starter README with the result as part of initialization. Preserve project-specific sections and describe the actual behavior when the feature is already known. The template describes Composer installation once the package is available to the consuming site and manual installation via a release ZIP.
4. Review the diff and search the plugin sources, tests, and README for the old package, ID, namespace, class filename, and dotted key prefix. The bundled skill files keep their reference examples. Locate the old installer value specifically in `composer.json`, since ordinary prose can mention a skeleton. Refresh Composer's autoload mappings with `composer install` and run the project's checks. For the lean skeleton, run `composer check` and optionally `composer test -- --filter testRegistersThePlugin`. Report issues with custom files separately from the rename.

The naming and override rules come from [the original initializer](https://github.com/presprog/kirby-skeleton-plugin/blob/081cc690e508aa3dda18493cfc9473f6af0ae0ff/classes/InitCommand.php) and [its tests](https://github.com/presprog/kirby-skeleton-plugin/blob/081cc690e508aa3dda18493cfc9473f6af0ae0ff/tests/PluginInitializerTest.php).
