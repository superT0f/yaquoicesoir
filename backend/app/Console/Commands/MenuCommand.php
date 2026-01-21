<?php

namespace App\Console\Commands;

use App\Models\Channel;
use App\Models\Programme;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

use function Laravel\Prompts\select;
use function Laravel\Prompts\confirm;
use function Laravel\Prompts\info;
use function Laravel\Prompts\warning;
use function Laravel\Prompts\error;
use function Laravel\Prompts\note;
use function Laravel\Prompts\table;

class MenuCommand extends Command
{
    protected $signature = 'menu';
    protected $description = '📺 Menu principal interactif - YaQuoiCeSoir';

    private array $stats = [];

    public function handle(): int
    {
        $this->clearScreen();
        $this->showBanner();
        $this->loadStats();
        
        do {
            $this->clearScreen();
            $this->showBanner();
            $this->loadStats();
            $choice = $this->showMainMenu();
            
            if ($choice === 'quit') {
                break;
            }
            
            $this->handleChoice($choice);
            
        } while (true);
        
        $this->clearScreen();
        $this->goodbye();
        
        return self::SUCCESS;
    }

    private function clearScreen(): void
    {
        // ANSI escape code to clear screen and move cursor to home position
        echo "\033[2J\033[H";
    }



    private function showBanner(): void
    {
        // Get version from pubspec.yaml
        $version = $this->getVersion();
        
        $this->newLine();
        
        // ASCII art with colors - simplified without borders
        $this->line('<fg=cyan;options=bold>    ██╗   ██╗ █████╗  ██████╗ ██╗   ██╗ ██████╗ ██╗</>');
        $this->line('<fg=cyan;options=bold>    ╚██╗ ██╔╝██╔══██╗██╔═══██╗██║   ██║██╔═══██╗██║</>');
        $this->line('<fg=cyan;options=bold>     ╚████╔╝ ███████║██║   ██║██║   ██║██║   ██║██║</>');
        $this->line('<fg=cyan;options=bold>      ╚██╔╝  ██╔══██║██║▄▄ ██║██║   ██║██║   ██║██║</>');
        $this->line('<fg=cyan;options=bold>       ██║   ██║  ██║╚██████╔╝╚██████╔╝╚██████╔╝██║</>');
        $this->line('<fg=cyan;options=bold>       ╚═╝   ╚═╝  ╚═╝ ╚══▀▀═╝  ╚═════╝  ╚═════╝ ╚═╝</>');
        $this->newLine();
        $this->line('<fg=blue;options=bold>     ██████╗███████╗███████╗ ██████╗ ██╗██████╗</>');
        $this->line('<fg=blue;options=bold>    ██╔════╝██╔════╝██╔════╝██╔═══██╗██║██╔══██╗</>');
        $this->line('<fg=blue;options=bold>    ██║     █████╗  ███████╗██║   ██║██║██████╔╝</>');
        $this->line('<fg=blue;options=bold>    ██║     ██╔══╝  ╚════██║██║   ██║██║██╔══██╗</>');
        $this->line('<fg=blue;options=bold>    ╚██████╗███████╗███████║╚██████╔╝██║██║  ██║</>');
        $this->line('<fg=blue;options=bold>     ╚═════╝╚══════╝╚══════╝ ╚═════╝ ╚═╝╚═╝  ╚═╝</>');
        
        $this->newLine();
        $this->line('     <fg=yellow;options=bold>📺 Guide TV intelligent et moderne 📺</>');
        $this->line('     <fg=green>✨ Trouvez le meilleur programme ce soir ! ✨</>');
        $this->newLine();
        
        // Version and links
        $this->line('     <fg=white>Version: ' . $version . '</>');
        $this->line('     <fg=gray>🌐 ' . rtrim(config('app.url'), '/') . '</>');
        $this->line('     <fg=gray>🦊 gitlab.com/SuperT0f/yaquoicesoir</>');
        
        $this->newLine();
        $this->line('<fg=magenta>' . str_repeat('─', 70) . '</>');
        $this->newLine();
    }

    private function getVersion(): string
    {
        $pubspecPath = base_path('../frontend/pubspec.yaml');
        
        if (!file_exists($pubspecPath)) {
            return '0.0.0';
        }
        
        $content = file_get_contents($pubspecPath);
        
        // Extract version from pubspec.yaml (format: version: 2.0.0+14)
        if (preg_match('/^version:\s*([0-9.]+)(?:\+[0-9]+)?/m', $content, $matches)) {
            return $matches[1];
        }
        
        return '0.0.0';
    }

    private function loadStats(): void
    {
        try {
            $this->stats = [
                'channels' => Channel::count(),
                'programmes' => Programme::count(),
                'programmes_today' => Programme::whereDate('start_time', today())->count(),
                'prime_time' => Programme::where('is_prime_time', true)->count(),
                'with_images' => Programme::whereNotNull('icon_url')->count(),
                'db_size' => $this->getDatabaseSize(),
                'images_size' => $this->getImagesSize(),
                'last_update' => Programme::max('updated_at'),
            ];
        } catch (\Exception $e) {
            // Log the error for debugging
            \Log::error('Failed to load stats: ' . $e->getMessage());
            $this->stats = [
                'channels' => 0,
                'programmes' => 0,
                'programmes_today' => 0,
                'prime_time' => 0,
                'with_images' => 0,
                'db_size' => '0 KB',
                'images_size' => '0 MB',
                'last_update' => null,
            ];
        }
    }

    private function getDatabaseSize(): string
    {
        try {
            $result = DB::select("
                SELECT 
                    ROUND(SUM(data_length + index_length) / 1024, 2) as size_kb
                FROM information_schema.TABLES 
                WHERE table_schema = DATABASE()
            ");
            return ($result[0]->size_kb ?? 0) . ' KB';
        } catch (\Exception) {
            return 'N/A';
        }
    }

    private function getImagesSize(): string
    {
        $path = public_path('images/progs');
        if (!is_dir($path)) {
            return '0 MB';
        }
        
        $size = 0;
        $iterator = new \RecursiveIteratorIterator(
            new \RecursiveDirectoryIterator($path, \RecursiveDirectoryIterator::SKIP_DOTS)
        );
        
        foreach ($iterator as $file) {
            $size += $file->getSize();
        }
        
        return round($size / 1024 / 1024, 2) . ' MB';
    }

    private function showMainMenu(): string
    {
        $this->displayStats();
        
        return select(
            label: '🎯 Que souhaitez-vous faire ?',
            options: [
                'import' => '📥 Import & Synchronisation',
                'export' => '📤 Export & Déploiement',
                'maintenance' => '🔧 Maintenance & Nettoyage',
                'stats' => '📊 Statistiques détaillées',
                'dev' => '💻 Outils développement',
                'quit' => '🚪 Quitter',
            ],
            default: 'import'
        );
    }

    private function displayStats(): void
    {
        $rows = [
            ['<fg=cyan>📊 Statistiques</>', sprintf('%d chaînes • %d programmes', $this->stats['channels'], $this->stats['programmes'])],
            ['<fg=cyan>💾 Base de données</>', $this->stats['db_size']],
            ['<fg=cyan>🖼️  Taille images</>', $this->stats['images_size']],
        ];
        
        if ($this->stats['last_update']) {
            array_splice($rows, 1, 0, [['<fg=cyan>🕐 Dernière MAJ</>', $this->stats['last_update']->diffForHumans()]]);
        }
        
        table(
            headers: ['', ''],
            rows: $rows
        );
        
        $this->newLine();
    }

    private function handleChoice(string $choice): void
    {
        match($choice) {
            'import' => $this->importMenu(),
            'export' => $this->exportMenu(),
            'maintenance' => $this->maintenanceMenu(),
            'stats' => $this->statsMenu(),
            'dev' => $this->devMenu(),
            default => null,
        };
    }

    private function importMenu(): void
    {
        $this->clearScreen();
        $this->showBanner();
        $this->showSectionHeader('📥 Import & Synchronisation');
        
        $choice = select(
            label: 'Choisissez une action',
            options: [
                'xmltv:import' => '📺 Importer depuis XMLTV (EPG)',
                'import:sql' => '💾 Importer depuis SQL',
                'channels:download-logos' => '🎨 Télécharger logos chaînes',
                'programs:download-images' => '🖼️  Télécharger images programmes',
                'tv:update' => '🔄 Mettre à jour données TV',
                'back' => '⬅️  Retour',
            ]
        );
        
        if ($choice === 'back') {
            return;
        }
        
        $this->clearScreen();
        $this->showBanner();
        
        match($choice) {
            'xmltv:import' => $this->executeCommand('xmltv:import'),
            'import:sql' => $this->executeCommandWithPrompt('import:sql', 'Fichier SQL'),
            'channels:download-logos' => $this->executeCommand('channels:download-logos'),
            'programs:download-images' => $this->executeCommand('programs:download-images'),
            'tv:update' => $this->executeCommand('tv:update'),
            default => null,
        };
    }

    private function exportMenu(): void
    {
        $this->clearScreen();
        $this->showBanner();
        $this->showSectionHeader('📤 Export & Déploiement');
        
        $choice = select(
            label: 'Choisissez une action',
            options: [
                'export:sql' => '💾 Exporter base de données (SQL.gz)',
                'sync:production' => '🚀 Déployer en production',
                'sync:adminer' => '🌐 Préparer pour Adminer',
                'back' => '⬅️  Retour',
            ]
        );
        
        if ($choice === 'back') {
            return;
        }
        
        $this->clearScreen();
        $this->showBanner();
        
        match($choice) {
            'export:sql' => $this->executeCommand('export:sql'),
            'sync:production' => $this->syncProduction(),
            'sync:adminer' => $this->syncAdminer(),
            default => null,
        };
    }

    private function maintenanceMenu(): void
    {
        $this->clearScreen();
        $this->showBanner();
        $this->showSectionHeader('🔧 Maintenance & Nettoyage');
        
        $choice = select(
            label: 'Choisissez une action',
            options: [
                'cache:clear' => '🗑️  Vider tous les caches',
                'optimize' => '⚡ Optimiser l\'application',
                'migrate' => '🔄 Exécuter migrations',
                'migrate:fresh' => '🆕 Réinitialiser base de données',
                'back' => '⬅️  Retour',
            ]
        );
        
        if ($choice === 'back') {
            return;
        }
        
        $this->clearScreen();
        $this->showBanner();
        
        match($choice) {
            'cache:clear' => $this->clearAllCaches(),
            'optimize' => $this->optimizeApp(),
            'migrate' => $this->executeCommand('migrate'),
            'migrate:fresh' => $this->migrateFresh(),
            default => null,
        };
    }

    private function statsMenu(): void
    {
        $this->clearScreen();
        $this->showBanner();
        $this->showSectionHeader('📊 Statistiques détaillées');
        
        $this->displayDetailedStats();
        
        if (confirm('Afficher les détails par chaîne ?', false)) {
            $this->displayChannelStats();
        }
        
        $this->newLine();
        info('Appuyez sur Entrée pour continuer...');
        fgets(STDIN);
    }

    private function devMenu(): void
    {
        $this->clearScreen();
        $this->showBanner();
        $this->showSectionHeader('💻 Outils développement');
        
        $choice = select(
            label: 'Choisissez une action',
            options: [
                'tinker' => '🧪 Laravel Tinker',
                'routes' => '🗺️  Lister les routes',
                'about' => 'ℹ️  Informations application',
                'test' => '🧪 Lancer les tests',
                'back' => '⬅️  Retour',
            ]
        );
        
        if ($choice === 'back') {
            return;
        }
        
        $this->clearScreen();
        $this->showBanner();
        
        match($choice) {
            'tinker' => $this->executeCommand('tinker'),
            'routes' => $this->executeCommand('route:list'),
            'about' => $this->executeCommand('about'),
            'test' => $this->executeCommand('test'),
            default => null,
        };
    }

    private function displayDetailedStats(): void
    {
        try {
            $primeTimeBreakdown = Programme::selectRaw('prime_time_slot, COUNT(*) as count')
                ->whereDate('start_time', '>=', today())
                ->whereNotNull('prime_time_slot')
                ->groupBy('prime_time_slot')
                ->pluck('count', 'prime_time_slot');
        } catch (\Exception $e) {
            $primeTimeBreakdown = collect();
        }
        
        table(
            headers: ['📊 Métrique', 'Valeur'],
            rows: [
                ['📺 Chaînes', $this->stats['channels']],
                ['🎬 Programmes total', number_format($this->stats['programmes'])],
                ['📅 Programmes aujourd\'hui', $this->stats['programmes_today']],
                ['⭐ ' . config('tv.slots.1.name') . ' (' . config('tv.slots.1.label') . ')', $primeTimeBreakdown->get(1, 0)],
                ['⭐⭐ ' . config('tv.slots.2.name') . ' (' . config('tv.slots.2.label') . ')', $primeTimeBreakdown->get(2, 0)],
                ['⭐⭐⭐ ' . config('tv.slots.3.name') . ' (' . config('tv.slots.3.label') . ')', $primeTimeBreakdown->get(3, 0)],
                ['🖼️  Avec images', $this->stats['with_images']],
                ['💾 Base de données', $this->stats['db_size']],
                ['🖼️  Taille images', $this->stats['images_size']],
            ]
        );
        
        $this->newLine();
    }

    private function displayChannelStats(): void
    {
        $channelStats = Channel::withCount([
            'programmes',
            'programmes as today_count' => fn($q) => $q->whereDate('start_time', today()),
            'programmes as with_images' => fn($q) => $q->whereNotNull('icon_url'),
        ])->get();
        
        $rows = $channelStats->map(fn($channel) => [
            $channel->name,
            number_format($channel->programmes_count),
            $channel->today_count,
            $channel->with_images . ' (' . ($channel->programmes_count > 0 
                ? round($channel->with_images / $channel->programmes_count * 100, 1) 
                : 0) . '%)',
        ])->toArray();
        
        table(
            headers: ['Chaîne', 'Total', 'Aujourd\'hui', 'Avec image'],
            rows: $rows
        );
        
        $this->newLine();
    }

    private function clearAllCaches(): void
    {
        $this->components->task('Nettoyage du cache applicatif', 
            fn() => $this->call('cache:clear') === 0
        );
        
        $this->components->task('Nettoyage du cache de configuration', 
            fn() => $this->call('config:clear') === 0
        );
        
        $this->components->task('Nettoyage du cache de routes', 
            fn() => $this->call('route:clear') === 0
        );
        
        $this->components->task('Nettoyage du cache de vues', 
            fn() => $this->call('view:clear') === 0
        );
        
        info('✅ Tous les caches ont été vidés avec succès !');
        $this->newLine();
    }

    private function optimizeApp(): void
    {
        $this->components->task('Optimisation de la configuration', 
            fn() => $this->call('config:cache') === 0
        );
        
        $this->components->task('Optimisation des routes', 
            fn() => $this->call('route:cache') === 0
        );
        
        $this->components->task('Optimisation des vues', 
            fn() => $this->call('view:cache') === 0
        );
        
        $this->components->task('Optimisation de l\'autoloader', function() {
            exec('composer dump-autoload -o 2>&1', $output, $code);
            return $code === 0;
        });
        
        info('✅ Application optimisée pour la production !');
        $this->newLine();
    }

    private function migrateFresh(): void
    {
        if (!confirm('⚠️  Voulez-vous vraiment réinitialiser la base ? Toutes les données seront perdues !', false)) {
            warning('Opération annulée');
            return;
        }
        
        $this->executeCommand('migrate:fresh');
    }

    private function syncProduction(): void
    {
        note('Cette opération va déployer le code et les assets en production');
        
        if (!confirm('Continuer ?', true)) {
            warning('Déploiement annulé');
            return;
        }
        
        info('🚀 Déploiement en cours...');
        $this->newLine();
        
        exec('cd ' . base_path('..') . ' && make deploy 2>&1', $output, $code);
        
        foreach ($output as $line) {
            $this->line($line);
        }
        
        if ($code === 0) {
            info('✅ Déploiement terminé avec succès !');
        } else {
            error('❌ Erreur lors du déploiement');
        }
        
        $this->newLine();
    }

    private function syncAdminer(): void
    {
        info('📤 Génération du dump SQL pour Adminer...');
        $this->newLine();
        
        exec('cd ' . base_path('..') . ' && make dump-sql 2>&1', $output, $code);
        
        foreach ($output as $line) {
            $this->line($line);
        }
        
        if ($code === 0) {
            info('✅ Dump SQL généré !');
            note('URL Adminer: ' . config('services.adminer_url'));
        } else {
            error('❌ Erreur lors de la génération du dump');
        }
        
        $this->newLine();
    }

    private function executeCommand(string $command): void
    {
        $this->newLine();
        info("🚀 Exécution de: php artisan $command");
        $this->newLine();
        
        $this->call($command);
        
        $this->newLine();
        info('✅ Commande terminée');
        $this->newLine();
    }

    private function executeCommandWithPrompt(string $command, string $promptLabel): void
    {
        $input = $this->ask($promptLabel);
        
        if (!$input) {
            warning('Opération annulée');
            return;
        }
        
        $this->newLine();
        info("🚀 Exécution de: php artisan $command $input");
        $this->newLine();
        
        $this->call($command, ['file' => $input]);
        
        $this->newLine();
    }

    private function showSectionHeader(string $title): void
    {
        $this->newLine();
        $this->line('<fg=magenta;options=bold>' . str_repeat('═', 70) . '</>');
        $this->line('<fg=magenta;options=bold>' . $title . '</>');
        $this->line('<fg=magenta;options=bold>' . str_repeat('═', 70) . '</>');
        $this->newLine();
    }

    private function goodbye(): void
    {
        $this->newLine(3);
        $this->line('     <fg=magenta>' . str_repeat('═', 60) . '</>');
        $this->line('     <fg=cyan;options=bold>           À bientôt sur YaQuoiCeSoir ! 👋</>');
        $this->line('     <fg=magenta>' . str_repeat('═', 60) . '</>');
        $this->newLine(2);
    }
}
