<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <meta name="workspace-url" content="{{ url('/workspace') }}">
    <meta name="workspace-pages" content="{{ json_encode(collect(config('workspace_pages'))->map(fn ($path) => route('workspace.page.'.$path))) }}">
    <meta name="web-push-public-key" content="{{ config('workspace.push.privateKey') ? config('workspace.push.publicKey') : '' }}">
    <meta name="service-worker-url" content="{{ url('/service-worker.js') }}">
    <meta name="theme-color" content="#6900c7">
    <link rel="manifest" href="{{ url('/manifest.webmanifest') }}">
    <link rel="apple-touch-icon" href="{{ url('/icons/asg-192.png') }}">
    <meta name="ci3-logo" content="{{ route('ci3.asset', ['file' => 'ASG-logo.png']) }}">
    <meta name="ci3-avatar" content="{{ route('ci3.asset', ['file' => 'profile-1.png']) }}">
    <link rel="icon" type="image/png" href="{{ route('ci3.asset', ['file' => 'ASG-logo.png']) }}">
    <link rel="stylesheet" href="{{ route('ci3.asset', ['file' => 'styles.css']) }}">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Oleo+Script:wght@400;700&amp;display=swap">
    <title>ASG Ledger &amp; Calendar</title>
    @vite('resources/js/app.js')
</head>
<body>
    <div id="app"></div>
    <noscript>Enable JavaScript to use ASG Ledger &amp; Calendar.</noscript>
</body>
</html>
