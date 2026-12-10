<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\PaymentStatus;
use App\Enums\ProjectStatus;
use App\Http\Controllers\Controller;
use App\Models\Camera;
use App\Models\EstimateLine;
use App\Models\Payment;
use App\Models\Project;
use Illuminate\Http\JsonResponse;

/** Manager overview figures (top of the Projects screen). */
class DashboardController extends Controller
{
    public function __invoke(): JsonResponse
    {
        $active = Project::query()->where('status', '!=', ProjectStatus::Completed)->pluck('id');
        $pending = Payment::query()->whereIn('project_id', $active)->where('status', PaymentStatus::Planned);

        return response()->json([
            'projects_total' => Project::query()->count(),
            'projects_active' => $active->count(),
            'pending_payments' => (int) (clone $pending)->sum('amount'),
            'pending_this_month' => (clone $pending)->whereBetween('due_on', [now()->startOfMonth(), now()->endOfMonth()])->count(),
            'overdue_payments' => (clone $pending)->where('due_on', '<', today())->count(),
            'estimate_total' => (int) EstimateLine::query()->sum('amount'),
            'cameras_total' => Camera::query()->count(),
            'cameras_online' => Camera::query()->where('is_online', true)->count(),
            'cameras_unassigned' => Camera::query()->whereNull('project_id')->count(),
        ]);
    }
}
