<?php

namespace App\Services;

use App\Enums\PaymentStatus;
use App\Models\EstimateLine;
use App\Models\Expense;
use App\Models\Payment;
use App\Models\Project;
use App\Models\User;

/**
 * Money figures of a project as a given user may see them. Clients only
 * count expenses shown to them, and never see the cash balance.
 */
class ProjectFinance
{
    /**
     * @return array{estimate_total: int, estimate_version: int, paid: int, due: int, spent: int, cash_balance: ?int, paid_percent: int, paid_count: int, next_payment: ?Payment}
     */
    public static function summary(Project $project, User $viewer): array
    {
        $estimate = (int) EstimateLine::query()->where('project_id', $project->id)->sum('amount');
        $paidQuery = Payment::query()->where('project_id', $project->id)->where('status', PaymentStatus::Paid);
        $paid = (int) (clone $paidQuery)->sum('paid_amount');
        $spent = (int) Expense::query()->where('project_id', $project->id)->visibleTo($viewer)->sum('amount');

        return [
            'estimate_total' => $estimate,
            'estimate_version' => (int) $project->estimateVersions()->max('number'),
            'paid' => $paid,
            'due' => max(0, $estimate - $paid),
            'spent' => $spent,
            'cash_balance' => $viewer->isManager() ? $paid - $spent : null,
            'paid_percent' => $estimate > 0 ? (int) round($paid * 100 / $estimate) : 0,
            'paid_count' => $paidQuery->count(),
            'next_payment' => self::nextPayment($project),
        ];
    }

    public static function nextPayment(Project $project): ?Payment
    {
        return Payment::query()
            ->where('project_id', $project->id)
            ->where('status', PaymentStatus::Planned)
            ->orderByRaw('due_on is null')
            ->orderBy('due_on')
            ->orderBy('id')
            ->first();
    }
}
