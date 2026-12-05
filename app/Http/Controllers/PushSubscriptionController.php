<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class PushSubscriptionController
{
    public function store(Request $request): Response
    {
        abort_unless(config('workspace.push.publicKey') && config('workspace.push.privateKey'), 503);

        $data = $request->validate([
            'endpoint' => ['required', 'string', 'max:2048', 'url:https'],
            'keys.p256dh' => ['required', 'regex:/^[A-Za-z0-9_-]{87}$/D'],
            'keys.auth' => ['required', 'regex:/^[A-Za-z0-9_-]{22}$/D'],
        ]);
        $url = parse_url($data['endpoint']);
        $host = strtolower($url['host'] ?? '');
        if (isset($url['user']) || isset($url['pass']) || isset($url['fragment'])
            || (isset($url['port']) && $url['port'] !== 443)
            || (! in_array($host, ['fcm.googleapis.com', 'updates.push.services.mozilla.com', 'web.push.apple.com'], true)
                && ! str_ends_with($host, '.push.apple.com'))) {
            throw ValidationException::withMessages(['endpoint' => 'Unsupported notification provider.']);
        }

        $record = [
            'endpoint_hash' => hash('sha256', $data['endpoint']),
            'user_id' => $request->user()->id,
            'endpoint' => $data['endpoint'],
            'public_key' => $data['keys']['p256dh'],
            'auth_token' => $data['keys']['auth'],
        ];
        DB::table('calendar_push_subscriptions')->upsert([$record], ['endpoint_hash'], ['user_id', 'endpoint', 'public_key', 'auth_token']);

        return response()->noContent();
    }

    public function destroy(Request $request): Response
    {
        $data = $request->validate(['endpoint' => ['required', 'string', 'max:2048']]);
        DB::table('calendar_push_subscriptions')->where('user_id', $request->user()->id)
            ->where('endpoint_hash', hash('sha256', $data['endpoint']))->delete();

        return response()->noContent();
    }
}
