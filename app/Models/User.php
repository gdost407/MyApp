<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;

class User extends Authenticatable
{
    protected $table = 'user';

    public $timestamps = false;

    protected $hidden = ['password', 'spass', 'remember_token'];

    public function matchesPassword(string $password): bool
    {
        $hash = (string) $this->password;

        return preg_match('/^[a-f0-9]{32}$/i', $hash)
            ? hash_equals(strtolower($hash), md5($password))
            : password_verify($password, $hash);
    }
}
