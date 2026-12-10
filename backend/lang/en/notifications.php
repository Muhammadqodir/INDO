<?php

return [
    'currency' => 'UZS',
    'payment_due' => [
        'title' => 'Payment due soon',
        'body' => ':title — :amount, by :date.',
    ],
    'payment_received' => [
        'title' => 'Payment received',
        'body' => ':title — :amount.',
    ],
    'expense_added' => [
        'title' => 'New expense added',
        'body' => ':title — :amount.',
    ],
    'stage_progress' => [
        'title' => 'Stage updated',
        'body' => ':stage: :from% → :to%.',
    ],
    'update_posted' => [
        'title' => 'New update: :stage',
        'body' => ':text',
    ],
    'file_version' => [
        'title' => 'File updated',
        'body' => ':title — :version. :note',
    ],
    'camera_offline' => [
        'title' => 'Camera offline',
        'body' => 'Lost connection to the “:camera” camera. Your manager is checking.',
    ],
];
