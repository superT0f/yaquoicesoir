<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class ImageProxyController extends Controller
{
    /**
     * Proxy pour les images externes
     * Permet de contourner les problèmes CORS
     */
    public function proxy(Request $request, string $url)
    {
        // Décoder l'URL (elle est encodée en base64 pour éviter les problèmes)
        try {
            $decodedUrl = base64_decode($url);
            
            // Vérifier que l'URL est valide et provient d'un domaine autorisé
            if (!filter_var($decodedUrl, FILTER_VALIDATE_URL)) {
                return response()->json(['error' => 'URL invalide'], 400);
            }
            
            // Domaine autorisé pour les podcasts
            $allowedDomain = 'cdn-images-3.listennotes.com';
            if (strpos($decodedUrl, $allowedDomain) === false) {
                return response()->json(['error' => 'Domaine non autorisé'], 403);
            }
            
            // Récupérer l'image depuis l'URL externe
            $response = Http::withOptions([
                'timeout' => 10,
                'allow_redirects' => true,
            ])->get($decodedUrl);
            
            if ($response->successful()) {
                // Retourner l'image avec les bons headers
                return response($response->body())
                    ->header('Content-Type', $response->header('Content-Type'))
                    ->header('Cache-Control', 'public, max-age=86400'); // Cache 1 jour
            } else {
                return response()->json(['error' => 'Image non trouvée'], 404);
            }
        } catch (\Exception $e) {
            Log::error('ImageProxy error: ' . $e->getMessage());
            return response()->json(['error' => 'Erreur du proxy'], 500);
        }
    }
    
    /**
     * Proxy pour les images des podcasts (version spécifique)
     */
    public function podcastImage(Request $request, string $path)
    {
        // Reconstruire l'URL complète
        $fullUrl = 'https://cdn-images-3.listennotes.com/podcasts/' . urldecode($path);
        
        try {
            $response = Http::withOptions([
                'timeout' => 10,
                'allow_redirects' => true,
            ])->get($fullUrl);
            
            if ($response->successful()) {
                return response($response->body())
                    ->header('Content-Type', $response->header('Content-Type'))
                    ->header('Cache-Control', 'public, max-age=86400');
            } else {
                // Retourner une image de fallback si l'image n'est pas trouvée
                return $this->getFallbackImage();
            }
        } catch (\Exception $e) {
            Log::error('PodcastImageProxy error: ' . $e->getMessage());
            return $this->getFallbackImage();
        }
    }
    
    /**
     * Retourne une image de fallback
     */
    private function getFallbackImage()
    {
        $fallbackPath = public_path('images/placeholders/podcast.svg');
        
        if (file_exists($fallbackPath)) {
            $image = file_get_contents($fallbackPath);
            return response($image)
                ->header('Content-Type', 'image/svg+xml');
        } else {
            // Créer une image SVG de fallback dynamique
            $svg = <<<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300" viewBox="0 0 300 300">
  <rect width="300" height="300" fill="#f0f0f0"/>
  <text x="150" y="150" font-family="Arial" font-size="24" text-anchor="middle" fill="#999">Podcast</text>
</svg>
SVG;
            return response($svg)
                ->header('Content-Type', 'image/svg+xml');
        }
    }
}
