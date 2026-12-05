# ASG Ledger & Calendar

This Laravel 13 and Vue 3 app ports the browser workflows from the CodeIgniter app in the parent directory. It includes the dashboard, calendar and event list, monthly and annual ledger, account balances, Karaz Hishob, particulars, and account settings. The locked dependencies require PHP 8.4.1 or later, Composer, and Node.js 20.19+ or 22.12+.

## Local setup

From this directory in PowerShell:

```powershell
composer install
Copy-Item .env.example .env
php artisan key:generate
New-Item database/database.sqlite -ItemType File
php artisan migrate
npm ci
npm run build
php artisan serve
```

Run the copy, key generation, and SQLite file creation on first setup. Use `npm run dev` in another terminal to enable hot reload. The local URL from `artisan serve` is normally http://127.0.0.1:8000. Register an account to try the empty database.

## Import existing CI3 data

1. Create a separate MySQL or MariaDB database for the Laravel app. With that empty database selected, import `../u239724452_asg.sql` using phpMyAdmin or the MySQL client. For a production move, take a fresh export at cutover so changes since the repository snapshot are included.
2. Set `DB_CONNECTION=mysql` and the new database's `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, and `DB_PASSWORD` in this app's `.env`. Set `SHARED_CALENDAR_USER=1` if account 1 contains the shared events intended for everyone. Remove that setting for a private-only calendar.
3. Run `php artisan config:clear` and `php artisan migrate --force`. The migration recognizes the imported `user`, `wallet`, and `calendar` tables and preserves their IDs and records. Use a database backup to roll back the imported schema.
4. Clear legacy plaintext passwords in the **Laravel database copy** with `UPDATE user SET spass = NULL;`. Laravel verifies the imported MD5 hashes and upgrades each hash on successful sign-in. The CI3 login code expects MD5, so give each app its own database during testing and rollback.
5. To retain existing profile photos, copy the authorized files referenced by `user.profile` to `storage/app/private/assets/Profile/`, retaining filenames. The SQL dump stores paths. Laravel serves the images through the signed-in user's profile endpoint.

## Deployment

Point the Apache document root or separate virtual host to this app's `public/` directory. Build with `npm ci` and `npm run build`, set `APP_URL` to the HTTPS URL, and set `APP_ENV=production`, `APP_DEBUG=false`, and `SESSION_SECURE_COOKIE=true`. The browser UI uses Laravel session authentication. The bundled Android APKs and old CI3 endpoint URLs require a separate client migration.

Run `php artisan test` to verify the application.

