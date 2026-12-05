<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

class BankTransferTest extends TestCase
{
    use RefreshDatabase;

    public function test_transfer_creates_and_maintains_two_linked_bank_entries(): void
    {
        $owner = User::forceCreate(['email' => 'owner@example.test', 'dob' => '1990-01-01']);
        $other = User::forceCreate(['email' => 'other@example.test', 'dob' => '1990-01-01']);
        $transfer = (string) Str::uuid();
        $data = ['transfer_id' => $transfer, 'date' => '2026-12-04', 'amount' => '100.25', 'from_bank' => 'SBI', 'to_bank' => 'HDFC'];
        $url = '/workspace/bank-transfers';

        $this->postJson($url, $data)->assertUnauthorized();
        $this->actingAs($owner)->postJson($url, ['to_bank' => 'sbi'] + $data)->assertUnprocessable();
        $this->postJson($url, $data)->assertCreated()->assertJsonPath('transfer_id', $transfer);
        $this->postJson($url, $data)->assertOk();
        $this->assertDatabaseCount('wallet', 2);
        $this->assertDatabaseHas('wallet', ['transfer_id' => $transfer, 'user_id' => $owner->id, 'type' => 'Debit', 'bank' => 'SBI', 'amount' => 100.25, 'perticular_type' => 'Bank']);
        $this->assertDatabaseHas('wallet', ['transfer_id' => $transfer, 'user_id' => $owner->id, 'type' => 'Credit', 'bank' => 'HDFC', 'amount' => 100.25, 'perticular_type' => 'Bank']);

        $this->actingAs($other)->patchJson($url.'/'.$transfer, $data)->assertNotFound();
        $this->deleteJson($url.'/'.$transfer)->assertNotFound();
        $this->actingAs($owner)->patchJson($url.'/'.$transfer, ['amount' => '200.55', 'to_bank' => 'ICICI'] + $data)->assertNoContent();
        $this->assertDatabaseHas('wallet', ['transfer_id' => $transfer, 'type' => 'Debit', 'amount' => 200.55]);
        $this->assertDatabaseHas('wallet', ['transfer_id' => $transfer, 'type' => 'Credit', 'bank' => 'ICICI', 'amount' => 200.55]);

        $id = DB::table('wallet')->where('transfer_id', $transfer)->value('id');
        $this->deleteJson('/workspace/transactions/'.$id)->assertNotFound();
        $this->deleteJson($url.'/'.$transfer)->assertNoContent();
        $this->assertDatabaseCount('wallet', 0);
    }
}
