<?php

declare(strict_types=1);

namespace PresProg\Skeleton\Tests;

use RuntimeException;

require_once dirname(__DIR__) . '/vendor/autoload.php';

function create_test_root(): string
{
    $root = sys_get_temp_dir() . '/kirby-plugin-test-' . bin2hex(random_bytes(8));

    if (!mkdir($root, permissions: 0o700)) {
        throw new RuntimeException('Could not create the Kirby test root: ' . $root);
    }

    return $root;
}
