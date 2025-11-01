<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class UpdateTvDataCommand extends Command
{
    protected $signature = 'tv:update 
                            {--skip-download : Skip downloading source file}
                            {--skip-images : Skip downloading program images}
                            {--skip-logos : Skip downloading channel logos}
                            {--prime-time-only : Import only prime time programs (19h-23h)}
                            {--all-programs : Import all programs (override default prime-time-only)}';

    protected $description = 'Complete TV data update: download source, import channels/programs, download images';

    public function handle()
    {
        $this->info("🚀 Starting complete TV data update...");
        $this->newLine();

        $startTime = now();

        // Step 1: Import XMLTV data
        $this->info("📺 Step 1: Importing XMLTV data...");
        $downloadOption = $this->option('skip-download') ? '' : '--download';
        $imagesOption = $this->option('skip-images') ? '' : '--download-images';
        
        // By default, import only prime time programs unless --all-programs is specified
        $primeTimeOption = '';
        if ($this->option('all-programs')) {
            $this->info("📅 Mode: Importing ALL programs");
        } elseif ($this->option('prime-time-only')) {
            $primeTimeOption = '--prime-time-only';
            $this->info("🌙 Mode: Importing PRIME TIME programs only (19h-23h)");
        } else {
            // Default to prime time only
            $primeTimeOption = '--prime-time-only';
            $this->info("🌙 Mode: Importing PRIME TIME programs only (19h-23h) - Use --all-programs to import all");
        }
        
        $exitCode = $this->call('xmltv:import', array_filter([
            $downloadOption,
            $imagesOption,
            $primeTimeOption,
        ]));

        if ($exitCode !== 0) {
            $this->error("❌ XMLTV import failed!");
            return Command::FAILURE;
        }

        $this->newLine();

        // Step 2: Download channel logos
        if (!$this->option('skip-logos')) {
            $this->info("🎨 Step 2: Downloading channel logos...");
            $this->call('channels:download-logos');
            $this->newLine();
        } else {
            $this->info("⏭️  Skipping channel logos download");
            $this->newLine();
        }

        // Step 3: Download remaining program images (if not done in import)
        if (!$this->option('skip-images')) {
            $this->info("🖼️  Step 3: Processing remaining program images...");
            $this->call('programs:download-images');
            $this->newLine();
        } else {
            $this->info("⏭️  Skipping program images download");
            $this->newLine();
        }

        $duration = $startTime->diffForHumans(now(), true);
        
        $this->info("✅ TV data update completed successfully!");
        $this->info("⏱️  Total time: {$duration}");

        return Command::SUCCESS;
    }
}
