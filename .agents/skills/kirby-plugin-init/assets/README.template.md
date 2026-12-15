# ${title}

${summary}

## Requirements

${kirby_requirement} and PHP `${php_requirement}`.

## Installation

When the package is available to your site's Composer repositories, install it from the site root.

```sh
composer require ${package}
```

For a manual installation, download the plugin ZIP attached to a GitHub release and extract `${installer_name}/` into `site/plugins/`. The release asset includes the Composer autoloader and runtime dependencies.

## Development

```sh
composer install
composer check
```

The development checks use CPX. Run `composer test` for PHPUnit or `composer fix` to apply the formatter and safe lint fixes.

## License

See [LICENSE](LICENSE).
