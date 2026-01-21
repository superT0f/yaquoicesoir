<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Prime Time Slots
    |--------------------------------------------------------------------------
    |
    | Define the time ranges for each prime time slot.
    | Slot 1: Usually the main evening program (20:45)
    | Slot 2: Second part of the evening (22:30)
    | Slot 3: Late night programs (00:00)
    |
    */
    'slots' => [
        1 => [
            'name' => 'Prime Time 1',
            'start' => '20:45',
            'label' => '20:45',
            'min_time' => 20.583, // 20:35
            'max_time' => 22.0,
        ],
        2 => [
            'name' => 'Prime Time 2',
            'start' => '22:30',
            'label' => '22:30',
            'min_time' => 22.0,
            'max_time' => 24.0,
        ],
        3 => [
            'name' => 'Prime Time 3',
            'start' => '00:00',
            'label' => '00:00',
            'min_time' => 0.0,
            'max_time' => 2.0,
        ],
    ],

    /*
    |--------------------------------------------------------------------------
    | Category Weights
    |--------------------------------------------------------------------------
    |
    | Weights for different categories used in importance score calculation.
    |
    */
    'category_weights' => [
        'film' => 5,
        'série' => 4,
        'sport' => 4,
        'documentaire' => 3,
        'journal' => 1,
        'default' => 2,
    ],
];
