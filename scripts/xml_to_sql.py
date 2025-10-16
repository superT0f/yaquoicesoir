#!/usr/bin/env python3
"""
XMLTV to SQL converter
Parses XMLTV files and generates SQL insert statements for TV channels and programs
Extracts program icons from <icon src="..."/> within programme tags
"""

import xml.etree.ElementTree as ET
import sys
import os
import json
import requests
import zipfile
from datetime import datetime
from pathlib import Path

# Import the image downloader
sys.path.append(os.path.dirname(__file__))
from download_images import ImageDownloader

# Configuration
CONFIG_FILE = 'config/channels.json'
DEFAULT_SOURCE_URL = 'https://xmltvfr.fr/xmltv/xmltv_tnt.zip'
DEFAULT_XML_FILE = 'data/xmltv_tnt.xml'

def load_channel_whitelist():
    """
    Load channel whitelist from the centralized Dart configuration
    """
    try:
        # Lire le fichier Dart des canaux
        channels_file = 'frontend/lib/config/channels.dart'
        if os.path.exists(channels_file):
            with open(channels_file, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Extraire les IDs des canaux depuis le fichier Dart
            import re
            pattern = r"id: '([^']+)'"
            channel_ids = re.findall(pattern, content)
            
            if channel_ids:
                print(f"✅ Loaded {len(channel_ids)} channels from centralized configuration")
                return set(channel_ids)
            else:
                print("⚠️  No channel IDs found in Dart configuration")
        else:
            print(f"⚠️  Centralized channels file not found: {channels_file}")
    except Exception as e:
        print(f"⚠️  Error loading centralized channels: {e}")
    
    # Fallback vers le fichier JSON existant
    try:
        if os.path.exists(CONFIG_FILE):
            with open(CONFIG_FILE, 'r', encoding='utf-8') as f:
                config = json.load(f)
                if 'channels' in config:
                    return set(config['channels'])
    except Exception as e:
        print(f"⚠️  Error loading JSON config: {e}")
    
    # Fallback final
    return {
        'TF1.fr',
        'France2.fr', 
        'France3.fr',
        'CanalPlus.fr',
        'Arte.fr',
        'M6.fr',
        'TMC.fr'
    }

def download_source_file(url=DEFAULT_SOURCE_URL, output_path=DEFAULT_XML_FILE):
    """
    Download and extract XMLTV source file
    """
    try:
        print(f"📥 Downloading source from: {url}")
        
        # Create data directory if it doesn't exist
        os.makedirs(os.path.dirname(output_path), exist_ok=True)
        
        # Download the zip file
        response = requests.get(url, timeout=30)
        response.raise_for_status()
        
        # Save zip file temporarily
        zip_path = output_path.replace('.xml', '.zip')
        with open(zip_path, 'wb') as f:
            f.write(response.content)
        
        print(f"✅ Downloaded: {zip_path}")
        
        # Extract the XML file
        with zipfile.ZipFile(zip_path, 'r') as zip_ref:
            # Look for XML files in the zip
            xml_files = [f for f in zip_ref.namelist() if f.endswith('.xml')]
            if not xml_files:
                raise Exception("No XML file found in the zip archive")
            
            # Use the first XML file found
            xml_file_in_zip = xml_files[0]
            with zip_ref.open(xml_file_in_zip) as xml_file, open(output_path, 'wb') as out_file:
                out_file.write(xml_file.read())
        
        print(f"✅ Extracted: {output_path}")
        
        # Clean up zip file
        os.remove(zip_path)
        
        return True
        
    except Exception as e:
        print(f"❌ Error downloading source: {e}")
        return False

def enhance_category_detection(programme_data):
    """
    Améliore la détection des catégories pour une meilleure pondération
    """
    title = programme_data['title'].lower()
    description = programme_data['description'].lower()
    
    # Détection avancée des catégories
    film_keywords = ['film', 'cinema', 'long métrage', 'feature']
    series_keywords = ['série', 'serie', 'épisode', 'episode', 'saison']
    sport_keywords = ['sport', 'football', 'rugby', 'tennis', 'basket', 'handball']
    doc_keywords = ['documentaire', 'docu', 'reportage']
    news_keywords = ['journal', 'info', 'actualité', 'news']
    
    if any(keyword in title or keyword in description for keyword in film_keywords):
        return 'Film'
    elif any(keyword in title or keyword in description for keyword in series_keywords):
        return 'Série'
    elif any(keyword in title or keyword in description for keyword in sport_keywords):
        return 'Sport'
    elif any(keyword in title or keyword in description for keyword in doc_keywords):
        return 'Documentaire'
    elif any(keyword in title or keyword in description for keyword in news_keywords):
        return 'Journal'
    
    return programme_data['category'] or 'Divers'

def clean_image_url(url):
    """Clean and validate image URL"""
    if not url:
        return ''
    
    # Remove common issues
    url = url.strip()
    
    # Ensure URL starts with http
    if url.startswith('//'):
        url = 'https:' + url
    elif not url.startswith(('http://', 'https://')):
        # Try to fix relative URLs from common XMLTV sources
        if 'xmltv.fr' in url:
            url = 'https:' + url if url.startswith('//') else 'https://' + url
        else:
            return ''  # Invalid URL
    
    return url

def parse_xmltv_file(xml_file_path, output_sql_file, download_images=False):
    """
    Parse XMLTV file and generate SQL insertion file
    Only processes channels from the whitelist
    Extracts program icons from <icon> tags within programme elements
    """
    try:
        tree = ET.parse(xml_file_path)
        root = tree.getroot()
    except Exception as e:
        print(f"Error reading XML file: {e}")
        return False

    # Load channel whitelist from config
    CHANNEL_WHITELIST = load_channel_whitelist()
    
    # Dictionary to store channels
    channels = {}
    programmes = []
    downloader = ImageDownloader()
    
    # Parse channels
    for channel in root.findall('channel'):
        channel_id = channel.get('id')
        
        # Skip channels not in whitelist
        if channel_id not in CHANNEL_WHITELIST:
            continue
            
        display_name = channel.find('display-name')
        
        if channel_id and display_name is not None:
            channels[channel_id] = {
                'display_name': display_name.text if display_name.text else '',
            }

    # Parse programs
    for programme in root.findall('programme'):
        channel_id = programme.get('channel')
        
        # Skip programs from channels not in whitelist
        if channel_id not in CHANNEL_WHITELIST:
            continue
            
        start = programme.get('start')
        stop = programme.get('stop')
        
        title_elem = programme.find('title')
        desc_elem = programme.find('desc')
        category_elem = programme.find('category')
        rating_elem = programme.find('rating')
        icon_elem = programme.find('icon')  # Extract program icon
        
        # Convert date format
        try:
            start_dt = datetime.strptime(start[:14], '%Y%m%d%H%M%S')
            stop_dt = datetime.strptime(stop[:14], '%Y%m%d%H%M%S')
        except (ValueError, TypeError) as e:
            print(f"Warning: Invalid date format for program {channel_id}, skipping: {e}")
            continue

        # Extract icon URL if present
        icon_url = ''
        if icon_elem is not None:
            clean_url = clean_image_url(icon_elem.get('src', ''))
            if download_images and clean_url:
                icon_url = downloader.download_and_get_local_url(clean_url, channel_id, start_dt)
            else:
                icon_url = clean_url
                
        programme_data = {
            'channel_id': channel_id,
            'start_time': start_dt.strftime('%Y-%m-%d %H:%M:%S'),
            'stop_time': stop_dt.strftime('%Y-%m-%d %H:%M:%S'),
            'title': title_elem.text if title_elem is not None else 'Title not available',
            'description': desc_elem.text if desc_elem is not None else '',
            'category': category_elem.text if category_elem is not None else '',
            'rating': rating_elem.find('value').text if rating_elem is not None else '',
            'icon_url': icon_url  # Store program icon
        }
        programme_data['category'] = enhance_category_detection(programme_data)
        programmes.append(programme_data)

    # Generate SQL file
    success = generate_sql_file(output_sql_file, channels, programmes)
    
    # Download images if requested
    if success and download_images:
        print(f"\n📊 Image Processing Summary:")
        print(f"  ✅ Successfully downloaded: {downloader.downloaded_count}")
        print(f"  ❌ Failed downloads: {downloader.failed_count}")
        print(f"  ⏭️  Skipped: {downloader.skipped_count}")
    
    return success

def generate_sql_file(output_sql_file, channels, programmes):
    """
    Generate SQL file with channel and program data
    Includes program icons in the programmes table
    """
    try:
        with open(output_sql_file, 'w', encoding='utf-8') as f:
            # Write header comment
            f.write("-- TV Channels and Programs SQL Import\n")
            f.write(f"-- Generated on: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
            f.write(f"-- Channels: {len(channels)}, Programs: {len(programmes)}\n")
            f.write("-- Program icons are extracted from <icon src='...'> tags within programme elements\n\n")
            
            # Insert channels (without icons)
            f.write("-- Channel insertion (without icons)\n")
            for channel_id, data in channels.items():
                display_name = data['display_name'].replace("'", "''")
                
                f.write(f"INSERT IGNORE INTO channels (channel_id, display_name) VALUES ('{channel_id}', '{display_name}');\n")
            
            # Insert programs with icons
            f.write("\n-- Program insertion (with icons)\n")
            programs_with_icons = 0
            for prog in programmes:
                title = prog['title'].replace("'", "''")
                description = prog['description'].replace("'", "''")
                category = prog['category'].replace("'", "''") if prog['category'] else ''
                rating = prog['rating'].replace("'", "''") if prog['rating'] else ''
                icon_url = prog['icon_url'].replace("'", "''") if prog['icon_url'] else ''
                
                if prog['icon_url']:
                    programs_with_icons += 1
                
                f.write(f"INSERT INTO programmes (channel_id, start_time, stop_time, title, description, category, rating, icon_url) VALUES ('{prog['channel_id']}', '{prog['start_time']}', '{prog['stop_time']}', '{title}', '{description}', '{category}', '{rating}', '{icon_url}');\n")
        
        print(f"✅ SQL file generated: {output_sql_file}")
        print(f"📺 Channels processed: {len(channels)}")
        print(f"🎬 Programs processed: {len(programmes)}")
        print(f"🖼️  Programs with icons: {programs_with_icons} ({programs_with_icons/len(programmes)*100:.1f}%)")
        print(f"📡 Whitelisted channels: {', '.join(sorted(channels.keys()))}")
        
        return True
        
    except Exception as e:
        print(f"❌ Error generating SQL file: {e}")
        return False

def display_whitelist():
    """
    Display the current channel whitelist
    """
    whitelist = load_channel_whitelist()
    print("Current channel whitelist:")
    for i, channel in enumerate(sorted(whitelist), 1):
        print(f"{i:2d}. {channel}")
def create_default_config():
    """
    Create a default channels configuration file
    """
    config_dir = os.path.dirname(CONFIG_FILE)
    if config_dir:
        os.makedirs(config_dir, exist_ok=True)
    
    default_config = {
        "channels": [
            "TF1.fr",
            "France2.fr",
            "France3.fr", 
            "CanalPlus.fr",
            "Arte.fr",
            "M6.fr",
            "TMC.fr"
        ]
    }
    
    try:
        with open(CONFIG_FILE, 'w', encoding='utf-8') as f:
            json.dump(default_config, f, indent=2, ensure_ascii=False)
        print(f"✅ Default config created: {CONFIG_FILE}")
        return True
    except Exception as e:
        print(f"❌ Error creating config: {e}")
        return False

if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--show-channels":
        display_whitelist()
        sys.exit(0)
    elif len(sys.argv) == 2 and sys.argv[1] == "--create-config":
        create_default_config()
        sys.exit(0)
    elif len(sys.argv) == 2 and sys.argv[1] == "--download-source":
        success = download_source_file()
        sys.exit(0 if success else 1)
    elif len(sys.argv) < 3:
        print("Usage: python xml_to_sql.py <xml_file> <output_sql_file> [--download-images]")
        print("Example: python xml_to_sql.py data/xmltv_fr.xml data/import_data.sql")
        print("\nOptions:")
        print("  --show-channels    Display whitelisted channels")
        print("  --create-config    Create default channels configuration file")
        print("  --download-source  Download and extract the default XMLTV source")
        print("  --download-images  Download images after SQL import (requires requests module)")
        sys.exit(1)
    
    xml_file = sys.argv[1]
    sql_file = sys.argv[2]
    download_images = len(sys.argv) > 3 and sys.argv[3] == "--download-images"
    
    # Check if we need to download the source first
    if not os.path.exists(xml_file) and xml_file == DEFAULT_XML_FILE:
        print(f"📥 Source file not found, downloading...")
        if not download_source_file():
            print(f"❌ Failed to download source file")
            sys.exit(1)
    
    if not os.path.exists(xml_file):
        print(f"❌ XML file not found: {xml_file}")
        sys.exit(1)
    
    # Create output directory if it doesn't exist
    os.makedirs(os.path.dirname(sql_file), exist_ok=True)
    
    # Check if requests module is available for image downloading
    if download_images:
        try:
            import requests
        except ImportError:
            print("❌ The 'requests' module is required for image downloading.")
            print("   Install it with: pip3 install requests")
            print("   Or run without --download-images option")
            sys.exit(1)
    
    success = parse_xmltv_file(xml_file, sql_file, download_images)
    sys.exit(0 if success else 1)