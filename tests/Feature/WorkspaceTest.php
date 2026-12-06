<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class WorkspaceTest extends TestCase
{
    use RefreshDatabase;

    public function test_remember_cookie_restores_legacy_login_until_logout(): void
    {
        $user = User::forceCreate([
            'email' => 'remember@example.test', 'dob' => '1990-01-01',
            'password' => md5('legacy-password'),
        ]);
        $cookieName = Auth::guard()->getRecallerName();
        $login = $this->postJson('/workspace/login', [
            'email' => $user->email, 'password' => 'legacy-password',
        ])->assertNoContent()->assertCookie($cookieName);
        $cookie = $login->getCookie($cookieName, decrypt: false);
        $this->assertGreaterThan(time(), $cookie->getExpiresTime());
        $this->assertTrue($cookie->isHttpOnly());

        $this->app['session']->flush();
        Auth::forgetGuards();
        $this->withUnencryptedCookie($cookieName, $cookie->getValue())->withCredentials()
            ->getJson('/workspace/data')->assertOk()->assertJsonPath('user.email', $user->email);
        $this->assertTrue(Auth::viaRemember());

        $this->postJson('/workspace/logout')->assertNoContent()->assertCookieExpired($cookieName);
        $this->app['session']->flush();
        Auth::forgetGuards();
        $this->getJson('/workspace/data')->assertUnauthorized();
    }

    public function test_legacy_login_upgrades_credentials_and_scopes_workspace(): void
    {
        $owner = User::forceCreate([
            'email' => 'owner@example.test', 'dob' => '1990-01-01',
            'password' => md5('legacy-password'), 'spass' => 'legacy-password',
        ]);
        $other = User::forceCreate(['email' => 'other@example.test', 'dob' => '1990-01-01']);
        config(['workspace.shared_calendar_user' => $owner->id]);

        $this->getJson('/workspace/data')->assertUnauthorized();
        $this->postJson('/workspace/login', [
            'email' => $owner->email, 'password' => 'legacy-password',
        ])->assertNoContent();
        $owner->refresh();
        $this->assertTrue(Hash::check('legacy-password', $owner->password));
        $this->assertNull($owner->spass);

        $transaction = [
            'date' => '2024-02-25', 'type' => 'Debit', 'bank' => 'Wallet',
            'amount' => 200, 'perticular' => 'Lunch', 'perticular_type' => 'Food', 'karaz' => false,
        ];
        $event = ['date' => '2024-02-25', 'type' => 'Event', 'title' => 'Reminder', 'repeat_this' => 'Monthly'];
        $walletId = $this->postJson('/workspace/transactions', $transaction)->assertCreated()->json('id');
        $eventId = $this->postJson('/workspace/events', $event)->assertCreated()->json('id');
        $this->postJson('/workspace/events', $event)->assertUnprocessable();
        $this->patchJson("/workspace/transactions/$walletId", array_replace($transaction, ['amount' => 250]))->assertNoContent();
        $this->getJson('/workspace/data')->assertOk()
            ->assertJsonPath('transactions.0.amount', 250)
            ->assertJsonMissingPath('user.password')->assertJsonMissingPath('user.spass');

        $this->actingAs($other);
        $this->getJson('/workspace/data')->assertOk()->assertJsonCount(0, 'transactions')
            ->assertJsonPath('events.0.editable', false);
        $this->patchJson("/workspace/events/$eventId", $event)->assertNotFound();
        $this->deleteJson("/workspace/transactions/$walletId")->assertNotFound();
        $this->deleteJson("/workspace/events/$eventId")->assertNotFound();

        $this->actingAs($owner);
        $this->deleteJson("/workspace/events/$eventId")->assertNoContent();
        $this->deleteJson("/workspace/transactions/$walletId")->assertNoContent();
    }

    public function test_registration_and_password_changes(): void
    {
        $this->postJson('/workspace/register', [
            'name' => 'New User', 'email' => 'new@example.test',
            'password' => 'first-password', 'password_confirmation' => 'first-password',
        ])->assertNoContent();
        $this->putJson('/workspace/password', [
            'current_password' => 'first-password',
            'password' => 'second-password', 'password_confirmation' => 'second-password',
        ])->assertNoContent();
        $this->postJson('/workspace/logout')->assertNoContent();
        $this->postJson('/workspace/login', [
            'email' => 'new@example.test', 'password' => 'second-password',
        ])->assertNoContent();
    }
}
