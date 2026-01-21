<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class UpdateTvDataCommand extends Command
{
    protected $signature = 'tv:update 
                            {--skip-download : Skip downloading source file}
                            {--skip-images : Skip downloading program images}
                            {--skip-logos : Skip downloading channel logos}
                            {--all-programs : Import all programs (overrides default prime-time-only)}
                            {--all-images : Download images for all programs (overrides default prime-time-only)}
                            {--debug : Show detailed debug information}';

    protected $description = 'Complete TV data update: download source, import channels/programs, download images';

    public function handle()
    {
        $this->info("🚀 Starting complete TV data update...");
        $this->newLine();

        $startTime = now();

        // Step 1: Import XMLTV data
        $this->info("📺 Step 1: Importing XMLTV data...");
        
        // By default, import only prime time programs unless --all-programs is specified
        if ($this->option('all-programs')) {
            $this->info("📅 Mode: Importing ALL programs");
        } else {
            $this->info("🌙 Mode: Importing PRIME TIME programs only (19h-23h) - Use --all-programs to import all");
        }
        
        $options = [];
        if (!$this->option('skip-download')) {
            $options['--download'] = true;
        }
        if ($this->option('all-programs')) {
            $options['--all-programs'] = true;
        }
        if ($this->option('debug')) {
            $options['--debug'] = true;
        }
        
        $exitCode = $this->call('xmltv:import', $options);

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
            $downloadOptions = [];
            if ($this->option('all-images')) {
                $downloadOptions['--all-images'] = true;
            }
            if ($this->option('debug')) {
                $downloadOptions['--debug'] = true;
            }
            $this->call('programs:download-images', $downloadOptions);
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
