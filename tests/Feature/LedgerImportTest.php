<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class LedgerImportTest extends TestCase
{
    use RefreshDatabase;

    public function test_csv_preview_and_import_skip_duplicates_and_linked_transfers(): void
    {
        $user = User::forceCreate(['email' => 'owner@example.test', 'dob' => '1990-01-01']);
        $url = '/workspace/ledger-import';
        $csv = "\xEF\xBB\xBFdate,type,bank,amount,description,particular,person,transfer_id\n"
            ."2026-12-04,Debit,SBI,20.50,\"Lunch, family\",Food,,\n"
            ."2026-12-04,Debit,SBI,20.5,\"Lunch, family\",Food,,\n"
            ."2026-12-04,Credit,HDFC,50,Transfer,Bank,,linked\n";
        $file = fn () => UploadedFile::fake()->createWithContent('ledger.csv', $csv);

        $this->post($url, ['file' => $file()], ['Accept' => 'application/json'])->assertUnauthorized();
        $this->actingAs($user)->post($url, ['file' => $file()], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('ready', 1)->assertJsonPath('duplicates', 1)->assertJsonPath('linked_transfers', 1);
        $this->assertDatabaseCount('wallet', 0);

        $this->post($url, ['file' => $file(), 'commit' => '1'], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('imported', 1);
        $this->post($url, ['file' => $file(), 'commit' => '1'], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('imported', 0)->assertJsonPath('duplicates', 2);
        $this->assertDatabaseHas('wallet', ['user_id' => $user->id, 'amount' => 20.50, 'perticular' => 'Lunch, family']);
    }

    public function test_invalid_rows_are_reported_before_any_rows_can_be_saved(): void
    {
        $user = User::forceCreate(['email' => 'owner@example.test', 'dob' => '1990-01-01']);
        $csv = "date,type,bank,amount,description,particular\n2026-12-04,Debit,SBI,12.75,Lunch,Food\n2026-02-30,Credit,SBI,42,Invalid,Other\n";
        $url = '/workspace/ledger-import';
        $file = fn () => UploadedFile::fake()->createWithContent('ledger.csv', $csv);
        $this->actingAs($user)->post($url, ['file' => $file()], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('errors.0.row', 3);
        $this->post($url, ['file' => $file(), 'commit' => '1'], ['Accept' => 'application/json'])->assertUnprocessable();
        $this->assertDatabaseCount('wallet', 0);
    }
}
