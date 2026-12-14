<?php

it('refuses to run project:init when application environment is production', function () {
    $originalEnv = app()->environment();
    app()->detectEnvironment(fn () => 'production');

    try {
        $this->artisan('project:init')
            ->expectsOutputToContain('disabled in production')
            ->assertExitCode(1);
    } finally {
        app()->detectEnvironment(fn () => $originalEnv);
    }
});
