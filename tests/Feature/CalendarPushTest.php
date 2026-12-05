<?php

namespace Tests\Feature;

use App\Models\User;
use GuzzleHttp\Psr7\Request;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Minishlink\WebPush\MessageSentReport;
use Minishlink\WebPush\Subscription;
use Minishlink\WebPush\WebPush;
use Mockery;
use Tests\TestCase;

class CalendarPushTest extends TestCase
{
    use RefreshDatabase;

    public function test_subscriptions_require_authentication_and_a_known_push_provider(): void
    {
        $user = User::forceCreate(['email' => 'owner@example.test', 'dob' => '1990-01-01']);
        $other = User::forceCreate(['email' => 'other@example.test', 'dob' => '1990-01-01']);
        config(['workspace.push.publicKey' => 'public', 'workspace.push.privateKey' => 'private']);

        $subscription = ['endpoint' => 'https://fcm.googleapis.com/fcm/send/test', 'keys' => [
            'p256dh' => str_repeat('A', 87), 'auth' => str_repeat('B', 22),
        ]];
        $this->postJson('/workspace/push-subscription', $subscription)->assertUnauthorized();
        $this->postJson('/workspace/bank-sms')->assertNotFound();
        $this->actingAs($user)->postJson('/workspace/push-subscription', ['endpoint' => 'https://127.0.0.1/'] + $subscription)
            ->assertUnprocessable();
        $this->postJson('/workspace/push-subscription', $subscription)->assertNoContent();
        $this->postJson('/workspace/push-subscription', $subscription)->assertNoContent();

        $this->actingAs($other)->deleteJson('/workspace/push-subscription', ['endpoint' => $subscription['endpoint']])->assertNoContent();
        $this->assertDatabaseCount('calendar_push_subscriptions', 1);
        $this->actingAs($user)->deleteJson('/workspace/push-subscription', ['endpoint' => $subscription['endpoint']])->assertNoContent();
        $this->assertDatabaseCount('calendar_push_subscriptions', 0);
    }

    public function test_daily_command_sends_once_only_to_subscribers_with_due_items(): void
    {
        $this->travelTo(now('Asia/Kolkata')->setDate(2026, 12, 4)->setTime(8, 0));
        config(['workspace.push' => ['publicKey' => 'public', 'privateKey' => 'private', 'subject' => 'https://example.test']]);
        foreach ([1, 2] as $userId) {
            $endpoint = 'https://fcm.googleapis.com/fcm/send/device-'.$userId;
            DB::table('calendar_push_subscriptions')->insert([
                'user_id' => $userId, 'endpoint' => $endpoint, 'endpoint_hash' => hash('sha256', $endpoint),
                'public_key' => str_repeat('A', 87), 'auth_token' => str_repeat('B', 22),
            ]);
        }

        foreach ([
            [1, 'Event', '2026-12-04', 'Once'],
            [1, 'ToDo', '2026-11-04', 'Monthly'],
            [1, 'Birthday', '1990-12-04', 'Once'],
            [1, 'Anniversary', '2017-12-04', 'Yearly'],
            [2, 'Event', '2026-12-05', 'Daily'],
        ] as [$userId, $type, $date, $repeat]) {
            DB::table('calendar')->insert(['user_id' => $userId, 'title' => $type, 'type' => $type, 'date' => $date, 'repeat_this' => $repeat]);
        }

        $push = Mockery::mock(WebPush::class);
        $this->instance(WebPush::class, $push);
        $push->shouldReceive('sendOneNotification')->once()
            ->withArgs(fn (Subscription $subscription, string $payload): bool => str_ends_with($subscription->getEndpoint(), 'device-1') &&
                json_decode($payload, true)['body'] === 'You have 4 calendar items today.')
            ->andReturn(new MessageSentReport(new Request('POST', 'https://fcm.googleapis.com/')));

        $this->artisan('calendar:send-reminders')->assertSuccessful();
        $this->artisan('calendar:send-reminders')->assertSuccessful();
        $this->assertDatabaseHas('calendar_push_subscriptions', ['user_id' => 1, 'last_sent_on' => '2026-12-04']);
        $this->assertDatabaseHas('calendar_push_subscriptions', ['user_id' => 2, 'last_sent_on' => null]);
    }
}
