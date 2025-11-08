<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class CleanEnvMiddleware
{
    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next)
    {
        // Check if .env has been corrupted with <current_datetime> tags
        $envFile = base_path('.env');
        if (file_exists($envFile)) {
            $content = file_get_contents($envFile);
            
            // If corrupted, remove the junk
            if (strpos($content, '<current_datetime>') !== false) {
                // Remove the corrupted lines
                $content = preg_replace('/<current_datetime>.*<\/current_datetime>/s', '', $content);
                $content = preg_replace('/<[^>]+>/s', '', $content);
                
                // Clean up excessive blank lines
                $content = preg_replace('/\n\n+/', "\n", $content);
                
                // Write back
                file_put_contents($envFile, $content);
                
                // Reload config
                @exec('php artisan config:clear 2>&1');
                @exec('php artisan config:cache 2>&1');
            }
        }
        
        return $next($request);
    }
}
