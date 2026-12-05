<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Database\Query\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class BankTransferController
{
    public function store(Request $request): JsonResponse
    {
        $data = $this->validated($request);
        $transfer = strtolower($request->validate(['transfer_id' => 'required|uuid'])['transfer_id']);
        $userId = (int) $request->user()->id;
        $created = DB::transaction(function () use ($data, $transfer, $userId): bool {
            User::query()->lockForUpdate()->findOrFail($userId);
            if ($this->entries($userId, $transfer)->exists()) {
                return false;
            }

            $common = $this->details($data) + [
                'user_id' => $userId,
                'transfer_id' => $transfer,
                'perticular_type' => 'Bank',
                'karaz' => false,
                'created' => now(),
            ];
            DB::table('wallet')->insert([
                $common + ['type' => 'Debit', 'bank' => $data['from_bank']],
                $common + ['type' => 'Credit', 'bank' => $data['to_bank']],
            ]);

            return true;
        });

        return response()->json(['transfer_id' => $transfer], $created ? 201 : 200);
    }

    public function update(Request $request, string $transfer): Response
    {
        $data = $this->validated($request);
        $userId = (int) $request->user()->id;
        DB::transaction(function () use ($data, $transfer, $userId): void {
            User::query()->lockForUpdate()->findOrFail($userId);
            $entries = $this->entries($userId, $transfer);
            abort_unless((clone $entries)->count() === 2, 404);
            $details = $this->details($data);
            (clone $entries)->where('type', 'Debit')->update($details + ['bank' => $data['from_bank']]);
            $entries->where('type', 'Credit')->update($details + ['bank' => $data['to_bank']]);
        });

        return response()->noContent();
    }

    public function destroy(Request $request, string $transfer): Response
    {
        $userId = (int) $request->user()->id;
        DB::transaction(function () use ($transfer, $userId): void {
            User::query()->lockForUpdate()->findOrFail($userId);
            abort_unless($this->entries($userId, $transfer)->delete(), 404);
        });

        return response()->noContent();
    }

    /** @return array{date: string, amount: string|float|int, from_bank: string, to_bank: string} */
    private function validated(Request $request): array
    {
        $data = $request->validate([
            'date' => 'required|date_format:Y-m-d',
            'amount' => 'required|numeric|decimal:0,2|min:0.01|max:2147483647.99',
            'from_bank' => 'required|string|max:20',
            'to_bank' => 'required|string|max:20',
        ]);

        if (strcasecmp($data['from_bank'], $data['to_bank']) === 0) {
            throw ValidationException::withMessages(['to_bank' => 'Choose a different destination account.']);
        }

        return $data;
    }

    /** @param array{date: string, amount: string|float|int, from_bank: string, to_bank: string} $data */
    private function details(array $data): array
    {
        return [
            'date' => $data['date'],
            'amount' => $data['amount'],
            'perticular' => 'Transfer from '.$data['from_bank'].' to '.$data['to_bank'],
        ];
    }

    private function entries(int $userId, string $transfer): Builder
    {
        return DB::table('wallet')->where('user_id', $userId)->where('transfer_id', $transfer);
    }
}
