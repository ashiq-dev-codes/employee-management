<?php

// API tokens only: no cookie/session (SPA) authentication and no CSRF route.
return [

    'stateful' => [],

    // Empty: Sanctum skips the session guards and reads only the bearer token.
    'guard' => [],

    // Minutes a token stays valid: 7 days (spec §3). Also written to each token's `expires_at`.
    'expiration' => 60 * 24 * 7,

    'token_prefix' => '',

    'routes' => false,

];
