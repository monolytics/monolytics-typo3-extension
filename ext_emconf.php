<?php

$EM_CONF[$_EXTKEY] = [
    'title' => 'Monolytics – Session Replay & Surveys',
    'description' => 'See how visitors use your website and ask them why. Session replay and website surveys, free to start.',
    'category' => 'fe',
    'author' => 'Monolytics',
    'author_email' => 'support@monolytics.app',
    'author_company' => 'Monolytics',
    'state' => 'stable',
    'version' => '0.0.0',
    'constraints' => [
        'depends' => [
            'php' => '8.2.0-8.5.99',
            'typo3' => '13.4.0-14.3.99',
        ],
        'conflicts' => [],
        'suggests' => [],
    ],
];
