<?php

declare(strict_types=1);

namespace PresProg\Skeleton\Tests;

use Kirby\Plugin\Plugin;
use PresProg\Skeleton\Skeleton;

final class PluginTest extends KirbyTestCase
{
    public function testRegistersThePlugin(): void
    {
        $plugins = $this->kirby->plugins();

        self::assertSame(['presprog/skeleton'], array_keys($plugins));
        $plugin = $plugins['presprog/skeleton'];
        self::assertInstanceOf(Plugin::class, $plugin);
        self::assertSame(dirname(__DIR__), $plugin->root());
        self::assertSame([], $plugin->extends());
    }

    public function testAutoloadsTheClassInAFreshApp(): void
    {
        self::assertSame(['presprog/skeleton'], array_keys($this->kirby->plugins()));
        self::assertTrue(class_exists(Skeleton::class));
    }
}
