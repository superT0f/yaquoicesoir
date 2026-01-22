<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>YaQuoiCeSoir Backoffice</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
        }

        .header {
            background: white;
            border-radius: 8px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }

        .header-content {
            flex: 1;
        }

        .logout-btn {
            background: #ef4444;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }

        .logout-btn:hover {
            background: #dc2626;
        }

        .header h1 {
            color: #667eea;
            font-size: 32px;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .header p {
            color: #666;
            font-size: 14px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }

        .stat-card-title {
            color: #999;
            font-size: 12px;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .stat-card-value {
            color: #667eea;
            font-size: 28px;
            font-weight: bold;
        }

        .commands {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }

        .command-card {
            background: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            cursor: pointer;
            transition: all 0.3s ease;
            border-left: 4px solid #ddd;
        }

        .command-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0,0,0,0.2);
        }

        .command-card.blue {
            border-left-color: #3b82f6;
        }

        .command-card.green {
            border-left-color: #10b981;
        }

        .command-card.orange {
            border-left-color: #f59e0b;
        }

        .command-card.purple {
            border-left-color: #a855f7;
        }

        .command-card.indigo {
            border-left-color: #6366f1;
        }

        .command-card.gray {
            border-left-color: #6b7280;
        }

        .command-icon {
            font-size: 24px;
            margin-bottom: 10px;
        }

        .command-name {
            font-weight: bold;
            color: #333;
            font-size: 14px;
            margin-bottom: 5px;
        }

        .command-desc {
            color: #999;
            font-size: 12px;
        }

        .button-group {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }

        button {
            flex: 1;
            padding: 8px 12px;
            border: none;
            border-radius: 4px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.2s;
            font-weight: 500;
        }

        .btn-run {
            background: #667eea;
            color: white;
        }

        .btn-run:hover {
            background: #5568d3;
        }

        .btn-run:disabled {
            background: #ccc;
            cursor: not-allowed;
        }

        .loading {
            display: none;
            text-align: center;
        }

        .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            animation: spin 1s linear infinite;
            margin: 0 auto 10px;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .output {
            background: #1e1e1e;
            color: #00ff00;
            padding: 15px;
            border-radius: 4px;
            font-family: 'Courier New', monospace;
            font-size: 12px;
            max-height: 300px;
            overflow-y: auto;
            margin-top: 10px;
            display: none;
        }

        .output.show {
            display: block;
        }

        .success {
            color: #10b981;
        }

        .error {
            color: #ef4444;
        }

        .warning {
            color: #f59e0b;
        }

        footer {
            text-align: center;
            color: white;
            margin-top: 40px;
            font-size: 12px;
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <div class="header-content">
                <h1>📺 YaQuoiCeSoir Backoffice</h1>
                <p>Control panel pour la gestion des données TV et images</p>
            </div>
            <form method="POST" action="{{ route('backoffice.logout') }}" style="margin: 0;">
                @csrf
                <button type="submit" class="logout-btn">🚪 Déconnexion</button>
            </form>
        </div>

        <!-- Statistics -->
        <div class="stats">
            @if(isset($stats['channels']))
                <div class="stat-card">
                    <div class="stat-card-title">Chaînes TV</div>
                    <div class="stat-card-value">{{ $stats['channels'] ?? 0 }}</div>
                </div>
            @endif

            @if(isset($stats['programmes']))
                <div class="stat-card">
                    <div class="stat-card-title">Programmes</div>
                    <div class="stat-card-value">{{ $stats['programmes'] ?? 0 }}</div>
                </div>
            @endif

            @if(isset($stats['prime_time']))
                <div class="stat-card">
                    <div class="stat-card-title">Prime Time</div>
                    <div class="stat-card-value">{{ $stats['prime_time'] ?? 0 }}</div>
                </div>
            @endif

            @if(isset($stats['with_images']))
                <div class="stat-card">
                    <div class="stat-card-title">Avec Images</div>
                    <div class="stat-card-value">{{ $stats['with_images'] ?? 0 }}</div>
                </div>
            @endif

            @if(isset($stats['disk_usage']))
                <div class="stat-card">
                    <div class="stat-card-title">Espace Images</div>
                    <div class="stat-card-value">{{ $stats['disk_usage'] ?? '0 B' }}</div>
                </div>
            @endif

            @if(isset($stats['last_import']))
                <div class="stat-card">
                    <div class="stat-card-title">Dernier Import</div>
                    <div class="stat-card-value" style="font-size: 12px;">{{ $stats['last_import']?->format('d/m H:i') ?? 'N/A' }}</div>
                </div>
            @endif
        </div>

        <!-- Commands -->
        <div class="commands">
            @foreach($commands as $cmd)
                <div class="command-card {{ $cmd['color'] }}" data-command="{{ $cmd['name'] }}">
                    <div class="command-icon">{{ $cmd['icon'] }}</div>
                    <div class="command-name">{{ $cmd['name'] }}</div>
                    <div class="command-desc">{{ $cmd['description'] }}</div>

                    <div class="button-group">
                        <button class="btn-run" onclick="executeCommand('{{ $cmd['name'] }}', event)">Lancer</button>
                        @if($cmd['name'] === 'podcasts:fetch')
                            <form method="POST" action="{{ url('/backoffice/command/podcasts:fetch') }}" style="margin:0;">
                                @csrf
                                <button type="submit" class="btn-run" style="background:#ff66b2;">Lancer (Rapide)</button>
                            </form>
                        @endif
                    </div>

                    <div class="loading">
                        <div class="spinner"></div>
                        <div style="color: #667eea; font-size: 12px;">En cours...</div>
                    </div>

                    <div class="output"></div>
                </div>
            @endforeach
        </div>

        <footer>
            <p>🚀 YaQuoiCeSoir v1.0 - Backoffice</p>
        </footer>
    </div>

    <script>
        async function executeCommand(command, event) {
            event.preventDefault();

            const card = document.querySelector(`[data-command="${command}"]`);
            const loading = card.querySelector('.loading');
            const output = card.querySelector('.output');
            const button = card.querySelector('button');

            button.disabled = true;
            loading.style.display = 'block';
            output.classList.remove('show');

            try {
                const response = await fetch(`/backoffice/command/${command}`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.content || '',
                    },
                });

                const data = await response.json();

                output.classList.add('show');

                if (data.success) {
                    output.innerHTML = `<div class="success">✅ Command executed successfully</div><pre>${data.output}</pre>`;
                    // Refresh stats after 2 seconds
                    setTimeout(() => location.reload(), 2000);
                } else {
                    output.innerHTML = `<div class="error">❌ Error</div><pre>${data.error || data.output}</pre>`;
                }
            } catch (error) {
                output.classList.add('show');
                output.innerHTML = `<div class="error">❌ Request failed: ${error.message}</div>`;
            } finally {
                loading.style.display = 'none';
                button.disabled = false;
            }
        }
    </script>

    <!-- CSRF Token for forms -->
    <meta name="csrf-token" content="{{ csrf_token() }}">
</body>
</html>
