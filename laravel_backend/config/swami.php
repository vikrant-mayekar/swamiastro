<?php

return [
    'demo_otp_enabled' => filter_var(
        env('OTP_DEMO_ENABLED', env('APP_ENV', 'production') !== 'production'),
        FILTER_VALIDATE_BOOLEAN
    ),
    'demo_otp_code' => (string) env('OTP_DEMO_CODE', '1234'),
    'otp_ttl_minutes' => (int) env('OTP_TTL_MINUTES', 5),
    'signup_wallet_bonus' => (int) env('SIGNUP_WALLET_BONUS', 450),
];
