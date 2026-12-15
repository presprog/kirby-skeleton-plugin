<?php

declare(strict_types=1);

namespace PresProg\Skeleton\Tests;

use Kirby\Cms\App;
use Kirby\Filesystem\Dir;
use Override;
use PHPUnit\Framework\TestCase;

abstract class KirbyTestCase extends TestCase
{
    final protected App $kirby;
    private ?string $root = null;

    #[Override]
    protected function setUp(): void
    {
        parent::setUp();

        $this->root = create_test_root();

        // App::destroy() clears the registry after each integration test.
        require dirname(__DIR__) . '/index.php';

        // Keep PHPUnit's error handler active while Kirby starts.
        $enableWhoops = App::$enableWhoops;
        App::$enableWhoops = false;

        try {
            $this->kirby = new App(['roots' => ['index' => $this->root]]);
        } finally {
            App::$enableWhoops = $enableWhoops;
        }
    }

    #[Override]
    protected function tearDown(): void
    {
        App::destroy();
        unset($this->kirby);

        if ($this->root !== null) {
            Dir::remove($this->root);
        }

        parent::tearDown();
    }
}
