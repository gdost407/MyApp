<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class LedgerImportController
{
    private const COLUMNS = ['date', 'type', 'bank', 'amount', 'description', 'particular'];

    public function __invoke(Request $request): JsonResponse
    {
        $data = $request->validate([
            'file' => ['required', 'file', 'extensions:csv', 'max:1024'],
            'commit' => ['sometimes', 'boolean'],
        ]);
        $userId = (int) $request->user()->id;
        [$rows, $errors, $transfers] = $this->read($data['file']);
        $commit = $request->boolean('commit');

        if ($commit && $errors !== []) {
            throw ValidationException::withMessages(['file' => 'Fix the invalid CSV rows before importing.']);
        }

        $process = function () use ($userId, $rows, $commit): array {
            if ($commit) {
                User::query()->lockForUpdate()->findOrFail($userId);
            }

            $dates = array_values(array_unique(array_column($rows, 'date')));
            $seen = [];
            foreach (array_chunk($dates, 500) as $part) {
                foreach (DB::table('wallet')->where('user_id', $userId)->whereIn('date', $part)->get() as $saved) {
                    $seen[$this->fingerprint((array) $saved)] = true;
                }
            }

            $new = [];
            $duplicates = 0;
            foreach ($rows as $row) {
                $key = $this->fingerprint($row);
                if (isset($seen[$key])) {
                    $duplicates++;

                    continue;
                }
                $seen[$key] = true;
                $new[] = $row;
            }

            if ($commit) {
                $created = now();
                foreach (array_chunk($new, 75) as $batch) {
                    DB::table('wallet')->insert(array_map(
                        fn (array $row): array => $row + ['user_id' => $userId, 'created' => $created],
                        $batch,
                    ));
                }
            }

            return [
                'ready' => count($new),
                'duplicates' => $duplicates,
                'sample' => array_slice($new, 0, 25),
                'imported' => $commit ? count($new) : 0,
            ];
        };

        $result = $commit ? DB::transaction($process) : $process();

        return response()->json($result + ['errors' => $errors, 'linked_transfers' => $transfers]);
    }

    private function read(UploadedFile $file): array
    {
        $handle = fopen($file->getPathname(), 'rb');
        if (! $handle) {
            throw ValidationException::withMessages(['file' => 'The CSV could not be read.']);
        }

        try {
            $header = fgetcsv($handle, escape: '') ?: [];
            $header = array_map(fn ($value): string => strtolower(trim((string) $value)), $header);
            if ($header) {
                $header[0] = preg_replace('/^\xEF\xBB\xBF/', '', $header[0]);
            }
            if (array_diff(self::COLUMNS, $header) || count($header) !== count(array_unique($header))) {
                throw ValidationException::withMessages(['file' => 'Use the ledger CSV template with date, type, bank, amount, description, and particular columns.']);
            }

            $rows = [];
            $errors = [];
            $transfers = 0;
            $line = 1;
            while (($values = fgetcsv($handle, escape: '')) !== false) {
                $line++;
                if ($line > 2001) {
                    throw ValidationException::withMessages(['file' => 'The CSV must contain at most 2,000 data rows.']);
                }
                if ($values === [null]) {
                    continue;
                }
                if (count($values) !== count($header) || ! mb_check_encoding($values, 'UTF-8')) {
                    $errors[] = ['row' => $line, 'message' => 'Column count or UTF-8 encoding is invalid.'];

                    continue;
                }

                $entry = array_combine($header, $values);
                if (trim($entry['transfer_id'] ?? '') !== '') {
                    $transfers++;

                    continue;
                }

                $record = [
                    'date' => trim($entry['date']),
                    'type' => ucfirst(strtolower(trim($entry['type']))),
                    'bank' => $this->text($entry['bank']),
                    'amount' => trim($entry['amount']),
                    'perticular' => $this->text($entry['description']),
                    'perticular_type' => $this->text($entry['particular']),
                    'karaz_user' => $this->text($entry['person'] ?? '') ?: null,
                ];
                $validator = Validator::make($record, [
                    'date' => 'required|date_format:Y-m-d',
                    'type' => 'required|in:Credit,Debit',
                    'bank' => 'required|string|max:20',
                    'amount' => 'required|numeric|decimal:0,2|min:0.01|max:2147483647.99',
                    'perticular' => 'nullable|string|max:10000',
                    'perticular_type' => 'required|string|max:50',
                    'karaz_user' => 'nullable|string|max:255',
                ], [], ['perticular' => 'description', 'perticular_type' => 'particular', 'karaz_user' => 'person']);
                if ($validator->fails()) {
                    $errors[] = ['row' => $line, 'message' => $validator->errors()->first()];

                    continue;
                }

                $rows[] = $record + ['karaz' => $record['karaz_user'] !== null];
            }

            return [$rows, $errors, $transfers];
        } finally {
            fclose($handle);
        }
    }

    private function text(string $value): string
    {
        return trim(preg_replace("/^'(?=[\\s\\x{FEFF}]*[=+\\-@]|[\\t\\r\\n])/u", '', $value));
    }

    private function fingerprint(array $row): string
    {
        return serialize([
            $row['date'], $row['type'], $row['bank'], number_format((float) $row['amount'], 2, '.', ''),
            trim((string) $row['perticular']), $row['perticular_type'], $row['karaz_user'] ?: null,
        ]);
    }
}
