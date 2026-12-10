<?php

namespace App\Console\Commands;

use App\Enums\PaymentStatus;
use App\Models\Payment;
use App\Services\Notifier;
use Illuminate\Console\Command;

/** Reminds clients once about each planned payment due within a week. */
class SendPaymentReminders extends Command
{
    protected $signature = 'indo:payment-reminders';

    protected $description = 'Remind clients of payments due within 7 days';

    public function handle(): int
    {
        $due = Payment::query()
            ->with('project')
            ->where('status', PaymentStatus::Planned)
            ->whereNull('reminded_at')
            ->whereNotNull('due_on')
            ->whereDate('due_on', '<=', today()->addDays(7))
            ->get();

        foreach ($due as $payment) {
            Notifier::clients($payment->project, 'payment_due', [
                'title' => $payment->title,
                'amount' => $payment->amount,
                'date' => $payment->due_on->format('d.m.Y'),
            ], ['screen' => 'finance']);
            $payment->forceFill(['reminded_at' => now()])->save();
        }
        $this->info("Reminded: {$due->count()}");

        return self::SUCCESS;
    }
}
