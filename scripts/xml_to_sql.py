#!/usr/bin/env python3
"""
XMLTV to SQL converter
Parses XMLTV files and generates SQL insert statements for TV channels and programs
Extracts program icons from <icon src="..."/> within programme tags
"""

import xml.etree.ElementTree as ET
import sys
import os
from datetime import datetime

# Channel whitelist - only these channels will be processed
CHANNEL_WHITELIST = {
    'TF1.fr',
    'France2.fr', 
    'France3.fr',
    'CanalPlus.fr',
    'Arte.fr',
    'M6.fr',
    'TMC.fr'
}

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

def parse_xmltv_file(xml_file_path, output_sql_file):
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
        return

    # Dictionary to store channels
    channels = {}
    programmes = []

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
                # Note: Channel icon is no longer stored, only program icons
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
            icon_url = icon_elem.get('src', '')
        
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
    generate_sql_file(output_sql_file, channels, programmes)

def generate_sql_file(output_sql_file, channels, programmes):
    """
    Generate SQL file with channel and program data
    Includes program icons in the programmes table
    """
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
    
    print(f"SQL file generated: {output_sql_file}")
    print(f"Channels processed: {len(channels)}")
    print(f"Programs processed: {len(programmes)}")
    print(f"Programs with icons: {programs_with_icons} ({programs_with_icons/len(programmes)*100:.1f}%)")
    print(f"Whitelisted channels: {', '.join(sorted(channels.keys()))}")

def display_whitelist():
    """
    Display the current channel whitelist
    """
    print("Current channel whitelist:")
    for i, channel in enumerate(sorted(CHANNEL_WHITELIST), 1):
        print(f"{i:2d}. {channel}")

def update_schema_for_program_icons():
    """
    Generate ALTER TABLE statement to add icon_url column to programmes table
    This should be executed once before running the import
    """
    alter_sql = """
-- Run this SQL once to add the icon_url column to programmes table
ALTER TABLE programmes ADD COLUMN icon_url VARCHAR(500) AFTER rating;
"""
    print("Schema update required for program icons:")
    print(alter_sql)
    
    # Write schema update to a file
    with open('update_schema_for_icons.sql', 'w') as f:
        f.write(alter_sql)
    print("Schema update script saved to: update_schema_for_icons.sql")

if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--show-channels":
        display_whitelist()
        sys.exit(0)
    elif len(sys.argv) == 2 and sys.argv[1] == "--update-schema":
        update_schema_for_program_icons()
        sys.exit(0)
    elif len(sys.argv) != 3:
        print("Usage: python xml_to_sql.py <xml_file> <output_sql_file>")
        print("Example: python xml_to_sql.py data/xmltv_fr.xml backend/sql/import_data.sql")
        print("\nOptions:")
        print("  --show-channels  Display whitelisted channels")
        print("  --update-schema  Generate schema update SQL for program icons")
        sys.exit(1)
    
    xml_file = sys.argv[1]
    sql_file = sys.argv[2]
    
    if not os.path.exists(xml_file):
        print(f"XML file not found: {xml_file}")
        sys.exit(1)
    
    # Create output directory if it doesn't exist
    os.makedirs(os.path.dirname(sql_file), exist_ok=True)
    
    parse_xmltv_file(xml_file, sql_file)