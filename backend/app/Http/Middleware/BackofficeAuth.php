<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class BackofficeAuth
{
    public function handle(Request $request, Closure $next)
    {
        // Check if user is authenticated for backoffice
        if (!session('backoffice_authenticated')) {
            // Allow login route without auth
            if ($request->routeIs('backoffice.login') || $request->routeIs('backoffice.authenticate')) {
                return $next($request);
            }
            
            return redirect()->route('backoffice.login');
        }

        return $next($request);
    }
}
