<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Minishlink\WebPush\Subscription;
use Minishlink\WebPush\WebPush;
use Throwable;

class SendCalendarReminders extends Command
{
    protected $signature = 'calendar:send-reminders';

    protected $description = 'Send a device reminder when calendar entries are due today';

    public function handle(WebPush $push): int
    {
        $auth = config('workspace.push');
        if (! $auth['publicKey'] || ! $auth['privateKey'] || ! $auth['subject']) {
            return self::SUCCESS;
        }

        $today = now('Asia/Kolkata')->toDateString();
        $sharedOwner = (int) config('workspace.shared_calendar_user');
        $failed = false;

        DB::table('calendar_push_subscriptions')->where(function ($query) use ($today): void {
            $query->whereNull('last_sent_on')->orWhere('last_sent_on', '<', $today);
        })->chunkById(100, function ($subscriptions) use ($push, $auth, $today, $sharedOwner, &$failed): void {
            $owners = $subscriptions->pluck('user_id')->push($sharedOwner)->filter()->unique();
            $events = DB::table('calendar')->whereIn('user_id', $owners)
                ->whereIn('type', ['Event', 'ToDo', 'Birthday', 'Anniversary'])->whereNotNull('date')
                ->get(['user_id', 'type', 'date', 'repeat_this'])
                ->filter(fn ($event): bool => self::occurs($event->type, $event->date, $event->repeat_this, $today))
                ->groupBy('user_id');

            foreach ($subscriptions as $subscription) {
                $count = $events->get($subscription->user_id, collect())->count();
                if ($sharedOwner && $sharedOwner !== (int) $subscription->user_id) {
                    $count += $events->get($sharedOwner, collect())->count();
                }
                if ($count === 0) {
                    continue;
                }

                $record = DB::table('calendar_push_subscriptions')->where('id', $subscription->id)
                    ->where('user_id', $subscription->user_id);
                try {
                    $report = $push->sendOneNotification(Subscription::create([
                        'endpoint' => $subscription->endpoint,
                        'publicKey' => $subscription->public_key,
                        'authToken' => $subscription->auth_token,
                        'contentEncoding' => 'aes128gcm',
                    ]), json_encode([
                        'title' => 'ASG calendar reminder',
                        'body' => $count === 1 ? 'You have 1 calendar item today.' : "You have {$count} calendar items today.",
                        'tag' => 'asg-reminders-'.$today,
                    ], JSON_THROW_ON_ERROR), ['TTL' => 14400], ['VAPID' => $auth]);

                    if ($report->isSuccess()) {
                        $record->update(['last_sent_on' => $today]);
                    } elseif ($report->isSubscriptionExpired()) {
                        $record->delete();
                    } else {
                        $failed = true;
                        Log::warning('Calendar push delivery failed.', ['subscription_id' => $subscription->id]);
                    }
                } catch (Throwable $exception) {
                    $failed = true;
                    Log::warning('Calendar push delivery failed.', ['subscription_id' => $subscription->id, 'exception_type' => $exception::class]);
                }
            }
        });

        return $failed ? self::FAILURE : self::SUCCESS;
    }

    private static function occurs(string $type, string $date, ?string $repeat, string $today): bool
    {
        if (in_array($type, ['Birthday', 'Anniversary'], true)) {
            return substr($date, 5) === substr($today, 5);
        }

        if ($date > $today) {
            return false;
        }

        return match ($repeat) {
            'Daily' => true,
            'Monthly' => substr($date, 8) === substr($today, 8),
            'Yearly' => substr($date, 5) === substr($today, 5),
            default => $date === $today,
        };
    }
}
