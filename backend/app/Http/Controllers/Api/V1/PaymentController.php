<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Finance\PayRequest;
use App\Http\Requests\Finance\SavePaymentRequest;
use App\Http\Resources\PaymentResource;
use App\Models\Payment;
use App\Models\Project;
use App\Services\Notifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;

/** Payment schedule and money received from the client. */
class PaymentController extends Controller
{
    public function index(Project $project): JsonResponse
    {
        $payments = $project->payments()
            ->orderByRaw('due_on is null')->orderBy('due_on')->orderBy('id')
            ->get();

        return response()->json(['data' => PaymentResource::collection($payments)]);
    }

    public function store(SavePaymentRequest $request, Project $project): PaymentResource
    {
        return new PaymentResource($project->payments()->create($request->validated()));
    }

    public function update(SavePaymentRequest $request, Payment $payment): PaymentResource
    {
        $payment->update($request->validated());

        return new PaymentResource($payment);
    }

    /** Records the money on this schedule row (with an optional receipt). */
    public function pay(PayRequest $request, Payment $payment): PaymentResource
    {
        $data = $request->safe()->only(['paid_amount', 'paid_on', 'method', 'note']);
        if ($receipt = $request->file('receipt')) {
            if ($payment->receipt_path) {
                Storage::delete($payment->receipt_path);
            }
            $data['receipt_path'] = $receipt->store($payment->project->storageDir().'/payments');
        }
        $payment->update([...$data, 'status' => PaymentStatus::Paid]);
        $payment->project->touch();

        if ($request->boolean('notify', true)) {
            Notifier::clients($payment->project, 'payment_received', [
                'title' => $payment->title, 'amount' => $payment->paid_amount,
            ], ['screen' => 'finance']);
        }

        return new PaymentResource($payment);
    }

    public function destroy(Payment $payment): JsonResponse
    {
        if ($payment->receipt_path) {
            Storage::delete($payment->receipt_path);
        }
        $payment->delete();

        return response()->json(['message' => __('messages.payments.deleted')]);
    }
}
