<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Finance\SaveExpenseRequest;
use App\Http\Resources\ExpenseResource;
use App\Models\EstimateLine;
use App\Models\Expense;
use App\Models\Project;
use App\Services\Notifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\Storage;

/** Spending history. Clients only get expenses marked visible to them. */
class ExpenseController extends Controller
{
    public function index(Request $request, Project $project): AnonymousResourceCollection
    {
        $expenses = $project->expenses()
            ->visibleTo($request->user())
            ->with(['stage', 'line'])
            ->when($request->query('stage_id'), fn ($q, $id) => $q->where('stage_id', $id))
            ->when($request->query('type'), fn ($q, $t) => $q->where('type', $t))
            ->latest('spent_on')->latest('id')
            ->paginate(min(100, (int) $request->query('per_page', 30)));

        return ExpenseResource::collection($expenses);
    }

    public function store(SaveExpenseRequest $request, Project $project): ExpenseResource
    {
        $expense = $project->expenses()->create([
            ...$this->values($request, $project),
            'created_by' => $request->user()->id,
        ]);
        $project->touch();

        if ($expense->visible_to_client) {
            Notifier::clients($project, 'expense_added', [
                'title' => $expense->title, 'amount' => $expense->amount, 'receipt' => $expense->receipt_path !== null,
            ], ['screen' => 'finance']);
        }

        return new ExpenseResource($expense->load(['stage', 'line']));
    }

    public function update(SaveExpenseRequest $request, Expense $expense): ExpenseResource
    {
        $expense->update($this->values($request, $expense->project, $expense));

        return new ExpenseResource($expense->load(['stage', 'line']));
    }

    public function destroy(Expense $expense): JsonResponse
    {
        if ($expense->receipt_path) {
            Storage::delete($expense->receipt_path);
        }
        $expense->delete();

        return response()->json(['message' => __('messages.expenses.deleted')]);
    }

    /** @return array<string, mixed> */
    private function values(SaveExpenseRequest $request, Project $project, ?Expense $expense = null): array
    {
        $data = $request->safe()->except(['receipt', 'remove_receipt']);

        // The smeta line decides the stage.
        if (! empty($data['estimate_line_id'])) {
            $data['stage_id'] = EstimateLine::query()->find($data['estimate_line_id'])->stage_id;
        }

        $quantity = $data['quantity'] ?? $expense?->quantity;
        $unitPrice = $data['unit_price'] ?? $expense?->unit_price;
        if (empty($data['amount']) && $quantity !== null && $unitPrice !== null
            && (array_key_exists('quantity', $data) || array_key_exists('unit_price', $data))) {
            $data['amount'] = (int) round((float) $quantity * (int) $unitPrice);
        }

        if ($expense?->receipt_path && ($request->boolean('remove_receipt') || $request->hasFile('receipt'))) {
            Storage::delete($expense->receipt_path);
            $data['receipt_path'] = null;
        }
        if ($receipt = $request->file('receipt')) {
            $data['receipt_path'] = $receipt->store($project->storageDir().'/receipts');
        }

        return $data;
    }
}
