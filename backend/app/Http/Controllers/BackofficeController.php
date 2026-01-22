<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Process;
use App\Models\Channel;
use App\Models\Programme;

class BackofficeController extends Controller
{
    /**
     * Home route
     */
    public function home()
    {
        return response()->json([
            'message' => 'Welcome to YaQuoiCeSoir',
            'version' => '1.0'
        ]);
    }

    /**
     * Show login form
     */
    public function login()
    {
        return view('backoffice.login');
    }

    /**
     * Authenticate user
     */
    public function authenticate(\Illuminate\Http\Request $request)
    {
        $password = env('BACKOFFICE_PASSWORD', 'admin');
        
        if ($request->input('password') === $password) {
            session(['backoffice_authenticated' => true]);
            return response()->json(['success' => true]);
        }

        return response()->json(['error' => 'Invalid password'], 401);
    }

    /**
     * Logout
     */
    public function logout()
    {
        session()->forget('backoffice_authenticated');
        return redirect()->route('backoffice.login');
    }

    /**
     * Display backoffice dashboard
     */
    public function index()
    {
        $stats = $this->getStats();
        $commands = $this->getAvailableCommands();

        return view('backoffice.index', [
            'stats' => $stats,
            'commands' => $commands,
        ]);
    }

    /**
     * Execute a command via API
     */
    public function executeCommand($command)
    {
        // AGGRESSIVE: Clean .env FIRST before anything else
        $this->aggressiveCleanEnv();

        $allowedCommands = [
            'tv:update' => 'Update TV data',
            'xmltv:import' => 'Import XMLTV data',
            'cache:clear' => 'Clear cache',
            'config:cache' => 'Cache config',
            'migrate' => 'Run migrations',
            'db:show' => 'Show database',
            'podcasts:fetch' => 'Fetch podcasts',
        ];

        if (!isset($allowedCommands[$command])) {
            return response()->json(['error' => 'Command not allowed'], 403);
        }

        try {
            // Clean again right before execution
            $this->aggressiveCleanEnv();
            
            $output = [];
            $process = Process::run("cd " . base_path() . " && php artisan {$command} 2>&1");
            
            if (!$process->successful()) {
                return response()->json([
                    'success' => false,
                    'error' => $process->errorOutput(),
                    'output' => $process->output(),
                ]);
            }

            return response()->json([
                'success' => true,
                'command' => $command,
                'output' => $process->output(),
                'time' => now()->toDateTimeString(),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Download images
     */
    public function downloadImages()
    {
        try {
            // Clear images
            $imagesPath = storage_path('app/public/images/progs');
            if (is_dir($imagesPath)) {
                $files = glob($imagesPath . '/*');
                foreach ($files as $file) {
                    if (is_file($file)) unlink($file);
                }
            }

            // Run tv:update
            $process = Process::run("cd " . base_path() . " && php artisan tv:update 2>&1");

            $imageCount = count(glob($imagesPath . '/*'));

            return response()->json([
                'success' => true,
                'message' => 'Images download started',
                'images_count' => $imageCount,
                'output' => $process->output(),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get database statistics
     */
    private function getStats()
    {
        try {
            return [
                'channels' => Channel::count(),
                'programmes' => Programme::count(),
                'prime_time' => Programme::where('prime_time_slot', 1)->count(),
                'with_images' => Programme::whereNotNull('program_icon_url')->count(),
                'disk_usage' => $this->getDiskUsage(),
                'cache_size' => $this->getCacheSize(),
                'last_import' => Programme::latest('created_at')->first()?->created_at,
            ];
        } catch (\Exception $e) {
            return ['error' => $e->getMessage()];
        }
    }

    /**
     * Get available commands
     */
    private function getAvailableCommands()
    {
        return [
            [
                'name' => 'tv:update',
                'description' => 'Update TV data with images',
                'icon' => '📺',
                'color' => 'blue',
            ],
            [
                'name' => 'xmltv:import',
                'description' => 'Import XMLTV data',
                'icon' => '📥',
                'color' => 'green',
            ],
            [
                'name' => 'podcasts:fetch',
                'description' => 'Fetch podcasts',
                'icon' => '🎙️',
                'color' => 'pink',
            ],
            [
                'name' => 'cache:clear',
                'description' => 'Clear all caches',
                'icon' => '🧹',
                'color' => 'orange',
            ],
            [
                'name' => 'config:cache',
                'description' => 'Cache configuration',
                'icon' => '⚙️',
                'color' => 'purple',
            ],
            [
                'name' => 'migrate',
                'description' => 'Run database migrations',
                'icon' => '🔄',
                'color' => 'indigo',
            ],
            [
                'name' => 'db:show',
                'description' => 'Show database info',
                'icon' => '🗄️',
                'color' => 'gray',
            ],
        ];
    }

    /**
     * Get disk usage
     */
    private function getDiskUsage()
    {
        $path = storage_path('app/public/images/progs');
        $size = 0;

        if (is_dir($path)) {
            $files = glob($path . '/*');
            foreach ($files as $file) {
                if (is_file($file)) {
                    $size += filesize($file);
                }
            }
        }

        return $this->formatBytes($size);
    }

    /**
     * Get cache size
     */
    private function getCacheSize()
    {
        $path = storage_path('framework/cache');
        $size = 0;

        if (is_dir($path)) {
            $files = glob($path . '/*');
            foreach ($files as $file) {
                if (is_file($file)) {
                    $size += filesize($file);
                }
            }
        }

        return $this->formatBytes($size);
    }

    /**
     * Format bytes to human readable
     */
    private function formatBytes($bytes, $precision = 2)
    {
        $units = ['B', 'KB', 'MB', 'GB'];
        $bytes = max($bytes, 0);
        $pow = floor(($bytes ? log($bytes) : 0) / log(1024));
        $pow = min($pow, count($units) - 1);
        $bytes /= (1 << (10 * $pow));

        return round($bytes, $precision) . ' ' . $units[$pow];
    }

    /**
     * Clean .env file if corrupted with <current_datetime> tags
     */
    private function cleanEnvIfNeeded()
    {
        $envFile = base_path('.env');
        if (!file_exists($envFile)) {
            return;
        }

        $content = file_get_contents($envFile);

        // Check if corrupted
        if (strpos($content, '<current_datetime>') === false &&
            strpos($content, '<') === false) {
            return; // Not corrupted
        }

        // Remove corruption
        $content = preg_replace('/<current_datetime>.*?<\/current_datetime>/s', '', $content);
        $content = preg_replace('/<[^>]+>/s', '', $content);
        $content = preg_replace('/\n\n+/', "\n", $content);
        $content = trim($content);

        // Write back
        @file_put_contents($envFile, $content . "\n");
    }

    /**
     * AGGRESSIVE: Clean .env completely and rebuild from scratch
     */
    private function aggressiveCleanEnv()
    {
        $envFile = base_path('.env');
        if (!file_exists($envFile)) {
            return;
        }

        $content = file_get_contents($envFile);
        
        // First pass: remove ALL lines with < or >
        $lines = explode("\n", $content);
        $cleanLines = [];
        
        foreach ($lines as $line) {
            // Skip empty lines and lines with XML/HTML
            if (trim($line) === '' || strpos($line, '<') !== false || strpos($line, '>') !== false) {
                continue;
            }
            
            // Keep valid KEY=value lines only
            if (preg_match('/^[A-Z_][A-Z0-9_]*=/', $line)) {
                $cleanLines[] = trim($line);
            }
        }
        
        // Rebuild .env with only valid lines
        $cleanContent = implode("\n", $cleanLines) . "\n";
        
        // Force write
        $bytes = @file_put_contents($envFile, $cleanContent, LOCK_EX);
        if ($bytes === false) {
            // If write fails, try with chmod
            @chmod($envFile, 0644);
            @file_put_contents($envFile, $cleanContent, LOCK_EX);
        }
    }
}
