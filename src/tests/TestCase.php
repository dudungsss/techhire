<?php

namespace Tests;

use Illuminate\Contracts\Console\Kernel;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    public function createApplication()
    {
        $app = require Application::inferBasePath() . '/bootstrap/app.php';

        $this->traitsUsedByTest = array_flip(class_uses_recursive(static::class));

        if (! file_exists($app->environmentFilePath()) && file_exists('/dev/null')) {
            $app->useEnvironmentPath('/dev');
            $app->loadEnvironmentFrom('null');
        }

        $app->make(Kernel::class)->bootstrap();

        return $app;
    }
}
