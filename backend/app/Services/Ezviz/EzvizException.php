<?php

namespace App\Services\Ezviz;

use Illuminate\Http\JsonResponse;
use RuntimeException;

/**
 * An EZVIZ Open Platform error (`code` != 200) or a failure to reach it.
 * Rendered as JSON with the EZVIZ code so clients can react (e.g. 20007 offline).
 */
class EzvizException extends RuntimeException
{
    public function __construct(public readonly string $ezvizCode, string $message, public readonly int $status = 422)
    {
        parent::__construct($message);
    }

    public function render(): JsonResponse
    {
        return response()->json([
            'message' => $this->getMessage(),
            'ezviz_code' => $this->ezvizCode,
        ], $this->status);
    }
}
