<?php

namespace App\Exceptions;

use RuntimeException;

/**
 * Thrown when any sale, delivery, transfer, or stock-reducing action
 * would push product stock below zero.
 */
class InsufficientStockException extends RuntimeException
{
    /** @var array<int, array<string, mixed>> */
    protected array $shortages;

    /**
     * @param  string  $message
     * @param  array<int, array<string, mixed>>  $shortages
     */
    public function __construct(string $message, array $shortages = [], int $code = 422)
    {
        parent::__construct($message, $code);
        $this->shortages = $shortages;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function getShortages(): array
    {
        return $this->shortages;
    }
}
