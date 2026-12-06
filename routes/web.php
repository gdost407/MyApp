<?php

use App\Http\Controllers\BankTransferController;
use App\Http\Controllers\LedgerImportController;
use App\Http\Controllers\PushSubscriptionController;
use App\Http\Controllers\WorkspaceController as Workspace;
use Illuminate\Support\Facades\Route;

Route::view('/', 'workspace');
foreach (config('workspace_pages') as $path) {
    Route::view($path, 'workspace')->name('workspace.page.'.$path);
}

Route::get('ci3-assets/{file}', function (string $file) {
    $assets = [
        'styles.css' => 'text/css; charset=UTF-8',
        'ASG-logo.png' => 'image/png',
        'profile-1.png' => 'image/png',
    ];

    abort_unless(isset($assets[$file]), 404);

    return response()->file(resource_path('ci3-assets/'.$file), ['Content-Type' => $assets[$file]]);
})->name('ci3.asset');

Route::prefix('workspace')->controller(Workspace::class)->group(function () {
    Route::post('login', 'login')->middleware('throttle:10,1');
    Route::post('register', 'register')->middleware('throttle:5,1');
    Route::middleware('auth')->group(function () {
        Route::post('push-subscription', [PushSubscriptionController::class, 'store'])->middleware('throttle:20,1');
        Route::delete('push-subscription', [PushSubscriptionController::class, 'destroy'])->middleware('throttle:20,1');
        Route::post('bank-transfers', [BankTransferController::class, 'store']);
        Route::patch('bank-transfers/{transfer}', [BankTransferController::class, 'update'])->whereUuid('transfer');
        Route::delete('bank-transfers/{transfer}', [BankTransferController::class, 'destroy'])->whereUuid('transfer');
        Route::post('ledger-import', LedgerImportController::class)->middleware('throttle:20,1');
        Route::get('data', 'data');
        Route::post('logout', 'logout');
        Route::patch('profile', 'profile');
        Route::put('password', 'password')->middleware('throttle:10,1');
        Route::get('photo', 'showPhoto');
        Route::post('photo', 'photo');
        Route::post('{kind}', 'save')->whereIn('kind', ['events', 'transactions']);
        Route::patch('{kind}/{id}', 'save')->whereIn('kind', ['events', 'transactions'])->whereNumber('id');
        Route::delete('{kind}/{id}', 'delete')->whereIn('kind', ['events', 'transactions'])->whereNumber('id');
    });
});
