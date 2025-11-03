<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class ExportSqlCommand extends Command
{
    protected $signature = 'export:sql 
                            {file? : Output SQL file path}
                            {--data-only : Export data only, no schema}
                            {--schema-only : Export schema only, no data}';

    protected $description = 'Export database to SQL file for manual upload';

    public function handle()
    {
        $file = $this->argument('file') ?: storage_path('app/database_export.sql');
        $useGzip = !$this->option('data-only') && !$this->option('schema-only'); // Gzip by default for full export
        
        // Add .gz extension if not present and using gzip
        if ($useGzip && !str_ends_with($file, '.gz')) {
            $file .= '.gz';
        }
        
        $this->info("📤 Exporting database to SQL file...");
        if ($useGzip) {
            $this->info("🗜️  Using gzip compression...");
        }
        $this->newLine();

        // Open file with gzip if needed
        if ($useGzip) {
            $fp = gzopen($file, 'wb9'); // 9 = maximum compression
        } else {
            $fp = fopen($file, 'w');
        }
        
        if (!$fp) {
            $this->error("Failed to create file: {$file}");
            return Command::FAILURE;
        }

        try {
            // Write header
            $this->writeHeader($fp, $useGzip);

            if (!$this->option('data-only')) {
                // Export schema
                $this->info("📋 Exporting schema...");
                $this->exportSchema($fp, $useGzip);
            }

            if (!$this->option('schema-only')) {
                // Export data (truncate first, in correct order for FK constraints)
                $this->info("📊 Exporting data...");
                $this->truncateTables($fp, $useGzip);
                $this->exportChannels($fp, $useGzip);
                $this->exportProgrammes($fp, $useGzip);
            }

            // Write footer
            $this->writeFooter($fp, $useGzip);

            if ($useGzip) {
                gzclose($fp);
            } else {
                fclose($fp);
            }

            $size = filesize($file);
            $sizeFormatted = $this->formatBytes($size);

            $this->newLine();
            $this->info("✅ Export completed!");
            $this->info("📁 File: {$file}");
            $this->info("📦 Size: {$sizeFormatted}");
            $this->newLine();
            $this->info("🌐 Upload this file to your Adminer UI:");
            $this->info("   1. Open Adminer in your browser");
            $this->info("   2. Select your database");
            $this->info("   3. Go to 'Import' tab");
            $this->info("   4. Upload: {$file}");
            $this->info("   5. Click 'Execute'");

            return Command::SUCCESS;

        } catch (\Exception $e) {
            if ($useGzip) {
                gzclose($fp);
            } else {
                fclose($fp);
            }
            $this->error("Export failed: " . $e->getMessage());
            return Command::FAILURE;
        }
    }

    private function fwrite_both($fp, string $data, bool $useGzip): void
    {
        if ($useGzip) {
            gzwrite($fp, $data);
        } else {
            fwrite($fp, $data);
        }
    }

    private function writeHeader($fp, bool $useGzip): void
    {
        $date = date('Y-m-d H:i:s');
        $this->fwrite_both($fp, "-- YaQuoiCeSoir Database Export\n", $useGzip);
        $this->fwrite_both($fp, "-- Generated: {$date}\n", $useGzip);
        $this->fwrite_both($fp, "-- Laravel Version: " . app()->version() . "\n", $useGzip);
        $this->fwrite_both($fp, "-- Compression: " . ($useGzip ? 'gzip' : 'none') . "\n", $useGzip);
        $this->fwrite_both($fp, "--\n\n", $useGzip);
        $this->fwrite_both($fp, "SET NAMES utf8mb4;\n", $useGzip);
        $this->fwrite_both($fp, "SET FOREIGN_KEY_CHECKS = 0;\n\n", $useGzip);
    }

    private function writeFooter($fp, bool $useGzip): void
    {
        $this->fwrite_both($fp, "\nSET FOREIGN_KEY_CHECKS = 1;\n", $useGzip);
    }

    private function exportSchema($fp, bool $useGzip): void
    {
        // Channels table
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "-- Table structure for channels\n", $useGzip);
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "DROP TABLE IF EXISTS `channels`;\n", $useGzip);
        $createChannels = DB::select("SHOW CREATE TABLE channels")[0];
        $createTableSql = $this->fixCollation($createChannels->{'Create Table'});
        $this->fwrite_both($fp, $createTableSql . ";\n\n", $useGzip);

        // Programmes table
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "-- Table structure for programmes\n", $useGzip);
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "DROP TABLE IF EXISTS `programmes`;\n", $useGzip);
        $createProgrammes = DB::select("SHOW CREATE TABLE programmes")[0];
        $createTableSql = $this->fixCollation($createProgrammes->{'Create Table'});
        $this->fwrite_both($fp, $createTableSql . ";\n\n", $useGzip);
    }

    private function fixCollation(string $sql): string
    {
        // Replace MySQL 8.0 collation with MySQL 5.7/MariaDB compatible one
        $sql = str_replace('utf8mb4_0900_ai_ci', 'utf8mb4_unicode_ci', $sql);
        return $sql;
    }

    private function truncateTables($fp, bool $useGzip): void
    {
        $this->info("  🗑️  Truncating tables (in correct order for FK constraints)...");
        
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "-- Truncate tables (child tables first)\n", $useGzip);
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        
        // Truncate child table first (programmes references channels)
        $this->fwrite_both($fp, "TRUNCATE TABLE `programmes`;\n", $useGzip);
        $this->fwrite_both($fp, "TRUNCATE TABLE `channels`;\n\n", $useGzip);
    }

    private function exportChannels($fp, bool $useGzip): void
    {
        $this->info("  📺 Exporting channels...");
        
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "-- Records of channels\n", $useGzip);
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        
        $channels = DB::table('channels')->get();
        $bar = $this->output->createProgressBar($channels->count());
        $bar->setFormat('Channels: %current%/%max% [%bar%] %percent:3s%%');

        foreach ($channels as $channel) {
            $values = [
                $this->escape($channel->channel_id),
                $this->escape($channel->display_name),
                $this->escape($channel->icon_url ?? null),
            ];
            
            $sql = sprintf(
                "INSERT INTO `channels` (`channel_id`, `display_name`, `icon_url`) VALUES (%s);\n",
                implode(', ', $values)
            );
            $this->fwrite_both($fp, $sql, $useGzip);
            $bar->advance();
        }
        
        $this->fwrite_both($fp, "\n", $useGzip);
        $bar->finish();
        $this->newLine();
    }

    private function exportProgrammes($fp, bool $useGzip): void
    {
        $this->info("  🎬 Exporting programmes...");
        
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        $this->fwrite_both($fp, "-- Records of programmes\n", $useGzip);
        $this->fwrite_both($fp, "-- ----------------------------\n", $useGzip);
        
        $programmes = DB::table('programmes')->get();
        $bar = $this->output->createProgressBar($programmes->count());
        $bar->setFormat('Programmes: %current%/%max% [%bar%] %percent:3s%%');

        // Use batch inserts for efficiency
        $batchSize = 100;
        $batch = [];
        $count = 0;

        foreach ($programmes as $programme) {
            $values = sprintf(
                "(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)",
                $this->escape($programme->channel_id),
                $this->escape($programme->start_time),
                $this->escape($programme->stop_time),
                $this->escape($programme->title),
                $this->escape($programme->description ?? null),
                $this->escape($programme->category ?? null),
                $this->escape($programme->rating ?? null),
                $this->escape($programme->icon_url ?? null),
                $this->escape($programme->prime_time_slot ?? null),
                $this->escape($programme->is_prime_time ?? 0),
                $this->escape($programme->importance_score ?? 0),
                $this->escape($programme->created_at ?? null),
                $this->escape($programme->updated_at ?? null)
            );
            
            $batch[] = $values;
            $count++;

            if (count($batch) >= $batchSize) {
                $sql = "INSERT INTO `programmes` (`channel_id`, `start_time`, `stop_time`, `title`, `description`, `category`, `rating`, `icon_url`, `prime_time_slot`, `is_prime_time`, `importance_score`, `created_at`, `updated_at`) VALUES\n";
                $sql .= implode(",\n", $batch) . ";\n";
                $this->fwrite_both($fp, $sql, $useGzip);
                $batch = [];
            }

            $bar->advance();
        }

        // Write remaining batch
        if (!empty($batch)) {
            $sql = "INSERT INTO `programmes` (`channel_id`, `start_time`, `stop_time`, `title`, `description`, `category`, `rating`, `icon_url`, `prime_time_slot`, `is_prime_time`, `importance_score`, `created_at`, `updated_at`) VALUES\n";
            $sql .= implode(",\n", $batch) . ";\n";
            $this->fwrite_both($fp, $sql, $useGzip);
        }
        
        $this->fwrite_both($fp, "\n", $useGzip);
        $bar->finish();
        $this->newLine();
    }

    private function escape($value): string
    {
        if ($value === null) {
            return 'NULL';
        }
        
        return "'" . addslashes($value) . "'";
    }

    private function formatBytes($bytes): string
    {
        if ($bytes >= 1073741824) {
            return number_format($bytes / 1073741824, 2) . ' GB';
        } elseif ($bytes >= 1048576) {
            return number_format($bytes / 1048576, 2) . ' MB';
        } elseif ($bytes >= 1024) {
            return number_format($bytes / 1024, 2) . ' KB';
        }
        return $bytes . ' bytes';
    }
}
