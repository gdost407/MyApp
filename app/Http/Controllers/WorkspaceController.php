<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

class WorkspaceController extends Controller
{
    public function login(Request $request)
    {
        $data = $request->validate(['email' => 'required|email|max:100', 'password' => 'required|string|max:1024']);
        $user = User::where('email', $data['email'])->first();

        if (! $user?->matchesPassword($data['password'])) {
            throw ValidationException::withMessages(['email' => 'The email or password is incorrect.']);
        }

        if (strlen($user->password) === 32) {
            $password = Hash::make($data['password']);
            User::whereKey($user->id)->where('password', $user->password)
                ->update(['password' => $password, 'spass' => null]);
            $user->password = $password;
        }

        Auth::login($user, remember: true);
        $request->session()->regenerate();

        return response()->noContent();
    }

    public function register(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:100',
            'email' => 'required|email|max:100|unique:user,email',
            'password' => 'required|string|min:8|max:72|confirmed',
        ]);
        $data['password'] = Hash::make($data['password']);
        Auth::login(User::forceCreate($data + ['dob' => today()->toDateString(), 'created' => now()]), remember: true);
        $request->session()->regenerate();

        return response()->noContent();
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->noContent();
    }

    public function data(Request $request)
    {
        $user = $request->user();
        $owners = array_filter([$user->id, config('workspace.shared_calendar_user')]);

        return response()->json([
            'user' => $user->only(['name', 'email', 'dob', 'address', 'state', 'city',
                'pincode', 'mobile', 'profile', 'month_limit', 'latitude', 'longitude']),
            'transactions' => DB::table('wallet')->where('user_id', $user->id)->latest('date')->latest('id')->get(),
            'events' => DB::table('calendar')->whereIn('user_id', $owners)->orderBy('date')->get()
                ->map(function ($event) use ($user) {
                    $event->editable = (int) $event->user_id === (int) $user->id;
                    unset($event->user_id);

                    return $event;
                }),
        ]);
    }

    public function profile(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:100', 'dob' => 'required|date_format:Y-m-d',
            'address' => 'nullable|string|max:10000', 'state' => 'nullable|string|max:50',
            'city' => 'nullable|string|max:50', 'pincode' => 'nullable|digits:6',
            'mobile' => 'nullable|digits:10', 'month_limit' => 'required|integer|min:0|max:2147483647',
            'latitude' => 'nullable|numeric|between:-90,90', 'longitude' => 'nullable|numeric|between:-180,180',
        ]);
        $request->user()->forceFill($data)->save();

        return response()->noContent();
    }

    public function password(Request $request)
    {
        $data = $request->validate([
            'current_password' => 'required|string', 'password' => 'required|string|min:8|max:72|confirmed',
        ]);

        DB::transaction(function () use ($request, $data) {
            $user = User::lockForUpdate()->findOrFail($request->user()->id);
            if (! $user->matchesPassword($data['current_password'])) {
                throw ValidationException::withMessages(['current_password' => 'The current password is incorrect.']);
            }

            $user->forceFill(['password' => Hash::make($data['password']), 'spass' => null])->save();
        });

        return response()->noContent();
    }

    public function photo(Request $request)
    {
        $request->validate(['photo' => 'required|image|mimes:jpg,jpeg,png,webp|max:2048']);
        $path = $request->file('photo')->store('profile-photos');
        abort_unless($path, 500);
        $request->user()->forceFill(['profile' => $path])->save();

        return response()->noContent();
    }

    public function showPhoto(Request $request)
    {
        $path = (string) $request->user()->profile;
        abort_unless(preg_match('~^(profile-photos|assets/[A-Za-z0-9_-]+)/[A-Za-z0-9_.-]+\.(jpe?g|png|webp|gif)$~iD', $path), 404);
        abort_unless(Storage::exists($path), 404);

        return Storage::response($path, headers: ['Cache-Control' => 'private, no-store']);
    }

    public function save(Request $request, string $kind, ?int $id = null)
    {
        $table = $kind === 'events' ? 'calendar' : 'wallet';
        $data = $request->validate(['date' => 'required|date_format:Y-m-d'] + ($kind === 'events' ? [
            'type' => 'required|in:Birthday,Anniversary,Event,ToDo',
            'title' => 'required|string|max:1000', 'description' => 'nullable|string|max:10000',
            'repeat_this' => 'required|in:Once,Daily,Monthly,Yearly',
        ] : [
            'type' => 'required|in:Credit,Debit', 'bank' => 'required|string|max:20',
            'amount' => 'required|numeric|decimal:0,2|min:0.01|max:2147483647.99', 'perticular' => 'required|string|max:10000',
            'perticular_type' => 'required|string|max:50', 'karaz' => 'required|boolean',
            'karaz_user' => 'nullable|required_if:karaz,true,1|string|max:255',
        ]));
        if ($kind === 'transactions' && ! $data['karaz']) {
            $data['karaz_user'] = null;
        }

        if ($id === null) {
            $userId = $request->user()->id;
            $keys = $kind === 'events' ? ['title', 'date', 'type'] : ['bank', 'date', 'type', 'amount', 'perticular'];
            $id = DB::transaction(function () use ($userId, $keys, $table, $data) {
                User::lockForUpdate()->findOrFail($userId);
                $match = array_intersect_key($data, array_flip($keys)) + ['user_id' => $userId];
                if (DB::table($table)->where($match)->exists()) {
                    throw ValidationException::withMessages(['entry' => 'This entry has already been added.']);
                }

                return DB::table($table)->insertGetId($data + ['user_id' => $userId, 'created' => now()]);
            });

            return response()->json(['id' => $id], 201);
        }

        DB::transaction(function () use ($request, $table, $id, $data) {
            $query = DB::table($table)->where('user_id', $request->user()->id)->where('id', $id);
            if ($table === 'wallet') {
                $query->whereNull('transfer_id');
            }
            abort_unless((clone $query)->lockForUpdate()->first(['id']), 404);
            $query->update($data);
        });

        return response()->noContent();
    }

    public function delete(Request $request, string $kind, int $id)
    {
        $table = $kind === 'events' ? 'calendar' : 'wallet';
        $entry = DB::table($table)->where('user_id', $request->user()->id)->where('id', $id);
        if ($table === 'wallet') {
            $entry->whereNull('transfer_id');
        }
        abort_unless($entry->delete(), 404);

        return response()->noContent();
    }
}
