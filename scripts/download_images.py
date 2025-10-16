#!/usr/bin/env python3
"""
Image downloader for TV programme icons
Downloads images from XMLTV data and stores them locally
"""

import os
import requests
import sys
import subprocess
from urllib.parse import urlparse
import hashlib
import time
from pathlib import Path

# Configuration
DB_NAME = 'yaquoicesoir'
IMAGE_CONFIG = {
    'download_dir': 'frontend/images/progs',
    'base_url': 'https://yaquoicesoir.prigent.site/assets/images/progs',
    'placeholder_url': 'https://yaquoicesoir.prigent.site/assets/images/placeholders/default.jpg',
    'timeout': 2,
    'max_retries': 2
}

class ImageDownloader:
    def __init__(self, db_name=DB_NAME):
        self.db_name = db_name
        self.config = IMAGE_CONFIG.copy()
        self.downloaded_count = 0
        self.failed_count = 0
        self.skipped_count = 0
        self.create_download_directory()

    def create_download_directory(self):
        """Create download directory if it doesn't exist"""
        Path(self.config['download_dir']).mkdir(parents=True, exist_ok=True)
        print(f"✓ Download directory: {self.config['download_dir']}")

    def get_file_extension(self, url):
        """Extract file extension from URL"""
        try:
            parsed = urlparse(url)
            path = parsed.path
            
            # Handle URLs with ports and paths properly
            if '.' in path:
                # Get the last part after the final slash
                filename = path.split('/')[-1]
                if '.' in filename:
                    extension = filename.split('.')[-1].lower()
                    # Only return valid image extensions
                    valid_extensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'svg'}
                    if extension in valid_extensions:
                        return extension
            
            # Default to jpg if no valid extension found
            return 'jpg'
        except Exception:
            return 'jpg'  # Fallback

    def generate_filename(self, url):
        """Generate unique filename from URL"""
        url_hash = hashlib.md5(url.encode()).hexdigest()[:10]
        ext = self.get_file_extension(url)
        return f"{url_hash}.{ext}"

    def download_image(self, url, local_path):
        """Download image from URL to local path"""
        try:
            response = requests.get(
                url, 
                timeout=self.config['timeout'],
                headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'}
            )
            response.raise_for_status()
            
            # Check if content is actually an image
            content_type = response.headers.get('content-type', '')
            if not content_type.startswith('image/'):
                print(f"  ⚠️  Not an image: {content_type}")
                return False
                
            with open(local_path, 'wb') as f:
                f.write(response.content)
                
            # Verify the file was written
            if os.path.getsize(local_path) > 0:
                return True
            else:
                os.remove(local_path)
                return False
                
        except Exception as e:
            print(f"  ❌ Download failed: {e}")
            # Clean up if file was partially downloaded
            if os.path.exists(local_path):
                os.remove(local_path)
            return False

    def download_and_get_local_url(self, image_url, programme_title, channel_id):
        """
        Download image and return local URL
        Returns local URL if successful, placeholder URL if failed
        """
        # Skip if URL is empty or invalid
        if not image_url or not image_url.startswith(('http://', 'https://')):
            print(f"  ⚠️  Skipping invalid URL for {channel_id}: {programme_title}")
            self.skipped_count += 1
            return self.config['placeholder_url']
        
        # Generate local filename and path
        filename = self.generate_filename(image_url)
        local_path = os.path.join(self.config['download_dir'], filename)
        new_url = f"{self.config['base_url']}/{filename}"
        
        # Check if already downloaded
        if os.path.exists(local_path):
            print(f"  ✅ Already downloaded: {filename}")
            self.downloaded_count += 1
            return new_url
        
        # Download image
        print(f"  📥 Downloading: {image_url}")
        success = False
        
        for attempt in range(self.config['max_retries']):
            if self.download_image(image_url, local_path):
                success = True
                break
            else:
                print(f"  🔄 Retry {attempt + 1}/{self.config['max_retries']}")
                time.sleep(1)
        
        if success:
            print(f"  ✅ Downloaded: {filename}")
            self.downloaded_count += 1
            return new_url
        else:
            print(f"  ❌ Download failed after {self.config['max_retries']} attempts")
            self.failed_count += 1
            return self.config['placeholder_url']

    def process_programmes_images(self, programmes):
        """
        Process images for a list of programmes and update their icon_url in place
        Returns the updated programmes list
        """
        print(f"📥 Processing images for {len(programmes)} programmes...")
        
        for i, programme in enumerate(programmes, 1):
            if i % 10 == 0 or i == len(programmes):
                print(f"  Progress: {i}/{len(programmes)}")
            
            image_url = programme.get('icon_url', '')
            title = programme.get('title', 'Unknown')[:30] + "..." if len(programme.get('title', '')) > 30 else programme.get('title', 'Unknown')
            channel_id = programme.get('channel_id', 'Unknown')
            
            # Download image and get local URL
            local_url = self.download_and_get_local_url(image_url, title, channel_id)
            programme['icon_url'] = local_url
            
            # Small delay to be respectful to servers
            time.sleep(0.2)
        
        # Summary
        print(f"\n📊 Image Processing Summary:")
        print(f"  ✅ Successfully downloaded: {self.downloaded_count}")
        print(f"  ❌ Failed downloads: {self.failed_count}")
        print(f"  ⏭️  Skipped: {self.skipped_count}")
        
        return programmes

    # The following methods are kept for backward compatibility with standalone usage
    def run_mysql_query(self, query):
        """Run MySQL query using command line and return results"""
        try:
            cmd = ['mysql', '-N', '-B', self.db_name, '-e', query]
            result = subprocess.run(cmd, capture_output=True, text=True, check=True)
            return result.stdout.strip().split('\n') if result.stdout else []
        except subprocess.CalledProcessError as e:
            print(f"❌ MySQL error: {e}")
            return []

    def run_mysql_command(self, command):
        """Execute MySQL command"""
        try:
            cmd = ['mysql', self.db_name, '-e', command]
            subprocess.run(cmd, check=True)
            return True
        except subprocess.CalledProcessError as e:
            print(f"❌ MySQL command error: {e}")
            return False

    def get_programs_with_images(self):
        """Get programs that have external image URLs"""
        query = """
            SELECT id, icon_url, channel_id, title 
            FROM programmes 
            WHERE icon_url IS NOT NULL 
            AND icon_url != '' 
            AND icon_url NOT LIKE '%assets/images/progs%'
        """
        
        lines = self.run_mysql_query(query)
        programs = []
        
        for line in lines:
            if line.strip():
                parts = line.split('\t')
                if len(parts) >= 4:
                    programs.append({
                        'id': parts[0],
                        'icon_url': parts[1],
                        'channel_id': parts[2],
                        'title': parts[3]
                    })
        
        return programs

    def update_program_image(self, program_id, new_image_url):
        """Update program with new image URL using MySQL command"""
        # Escape single quotes for SQL
        new_image_url_escaped = new_image_url.replace("'", "''")
        
        command = f"""
            UPDATE programmes 
            SET icon_url = '{new_image_url_escaped}' 
            WHERE id = {program_id}
        """
        
        return self.run_mysql_command(command)

    def download_and_update_images(self):
        """Legacy method for standalone usage"""
        programs = self.get_programs_with_images()
        total = len(programs)
        
        if total == 0:
            print("ℹ️  No programs with external images found")
            return True
        
        print(f"📥 Found {total} programs with external images")
        
        for i, program in enumerate(programs, 1):
            program_id = program['id']
            image_url = program['icon_url']
            channel = program['channel_id']
            title = program['title'][:30] + "..." if len(program['title']) > 30 else program['title']
            
            print(f"[{i}/{total}] 📺 {channel}: {title}")
            
            local_url = self.download_and_get_local_url(image_url, title, channel)
            self.update_program_image(program_id, local_url)
        
        return self.failed_count == 0

    def update_missing_images_to_placeholder(self):
        """Update programs with missing or empty images to use placeholder"""
        command = f"""
            UPDATE programmes 
            SET icon_url = '{self.config['placeholder_url']}' 
            WHERE icon_url IS NULL 
            OR icon_url = '' 
            OR icon_url NOT LIKE 'http%'
        """
        
        if self.run_mysql_command(command):
            print("✅ Updated missing images to use placeholder")
            return True
        else:
            print("❌ Failed to update placeholder images")
            return False

    def process_all_images(self):
        """Complete image processing: download + update placeholders"""
        success1 = self.download_and_update_images()
        success2 = self.update_missing_images_to_placeholder()
        return success1 and success2

def main():
    """Main function for command line usage"""
    if len(sys.argv) > 1 and sys.argv[1] == "--placeholder-only":
        downloader = ImageDownloader()
        downloader.update_missing_images_to_placeholder()
    else:
        downloader = ImageDownloader()
        downloader.process_all_images()

if __name__ == "__main__":
    main()