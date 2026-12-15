<?php

declare(strict_types=1);

use Kirby\Cms\App;

$autoload = __DIR__ . '/vendor/autoload.php';

if (is_file($autoload)) {
    require_once $autoload;
}

App::plugin('presprog/skeleton', []);
