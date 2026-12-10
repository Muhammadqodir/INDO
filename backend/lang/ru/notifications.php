<?php

return [
    'currency' => 'сум',
    'payment_due' => [
        'title' => 'Скоро срок платежа',
        'body' => ':title — :amount, до :date.',
    ],
    'payment_received' => [
        'title' => 'Платёж получен',
        'body' => ':title — :amount.',
    ],
    'expense_added' => [
        'title' => 'Добавлен новый расход',
        'body' => ':title — :amount.',
    ],
    'stage_progress' => [
        'title' => 'Этап обновлён',
        'body' => ':stage: :from% → :to%.',
    ],
    'update_posted' => [
        'title' => 'Новость: :stage',
        'body' => ':text',
    ],
    'file_version' => [
        'title' => 'Файл обновлён',
        'body' => ':title — :version. :note',
    ],
    'camera_offline' => [
        'title' => 'Камера офлайн',
        'body' => 'Нет связи с камерой «:camera». Менеджер проверяет.',
    ],
];
