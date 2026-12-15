<?php

declare(strict_types=1);

use Composer\InstalledVersions;

if (!function_exists('cpx_require')) {
    throw new RuntimeException('Run PHPStan with composer analyze.');
}

$packages = [
    'phpstan/phpstan:2.4.0',
    'phpunit/phpunit:13.5.2',
];
cpx_require(...$packages);

$phpstan = InstalledVersions::getInstallPath('phpstan/phpstan') . '/phpstan';
$autoload = dirname($phpstan, levels: 3) . '/autoload.php';

// Pass the sandbox autoloader to the PHPStan CLI and its analysis workers.
$_SERVER['argv'] = [$phpstan, 'analyse', '--autoload-file=' . $autoload];
require $phpstan;
