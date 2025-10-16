import requests
import os
from xml.etree import ElementTree as ET
from urllib.parse import urlparse
import time

def download_channel_logos(xml_content):
    # Parser le XML
    root = ET.fromstring(xml_content)
    
    # Créer un dossier pour les logos
    os.makedirs("channel_logos", exist_ok=True)
    
    # En-têtes pour éviter les blocages
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
        'Accept': 'image/webp,image/apng,image/*,*/*;q=0.8',
        'Accept-Language': 'fr-FR,fr;q=0.9,en;q=0.8',
        'Accept-Encoding': 'gzip, deflate, br',
        'DNT': '1',
        'Connection': 'keep-alive',
        'Upgrade-Insecure-Requests': '1',
    }
    
    # Session pour maintenir les cookies et headers
    session = requests.Session()
    session.headers.update(headers)
    
    # Parcourir toutes les balises channel
    for channel in root.findall("channel"):
        channel_id = channel.get("id")
        icon_element = channel.find("icon")
        
        if channel_id and icon_element is not None:
            logo_url = icon_element.get("src")
            
            if logo_url:
                # Nettoyer l'ID (supprimer .fr)
                clean_id = channel_id.replace(".fr", "")
                
                # Obtenir l'extension du fichier depuis l'URL
                parsed_url = urlparse(logo_url)
                extension = os.path.splitext(parsed_url.path)[1]
                
                # Si pas d'extension, utiliser .png par défaut
                if not extension:
                    extension = ".png"
                # Si extension contient des paramètres, les supprimer
                elif '?' in extension:
                    extension = extension.split('?')[0]
                
                filename = f"{clean_id}{extension}"
                filepath = os.path.join("channel_logos", filename)
                
                # Vérifier si le fichier existe déjà
                if os.path.exists(filepath):
                    print(f"✓ Déjà existant: {filename}")
                    continue
                
                try:
                    print(f"Téléchargement de {logo_url} -> {filename}")
                    
                    # Télécharger l'image avec la session
                    response = session.get(logo_url, stream=True, timeout=30)
                    response.raise_for_status()
                    
                    # Sauvegarder le fichier
                    with open(filepath, 'wb') as f:
                        for chunk in response.iter_content(chunk_size=8192):
                            if chunk:
                                f.write(chunk)
                    
                    print(f"✓ Téléchargé: {filename}")
                    
                except requests.exceptions.HTTPError as e:
                    if e.response.status_code == 403:
                        print(f"✗ Accès refusé (403) pour {clean_id}, tentative alternative...")
                        # Essayer avec wget en ligne de commande
                        try:
                            import subprocess
                            # Utiliser wget avec les bons en-têtes
                            wget_cmd = [
                                'wget', 
                                '--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                                '--header=Accept: image/webp,image/*,*/*;q=0.8',
                                '-O', filepath,
                                logo_url
                            ]
                            result = subprocess.run(wget_cmd, capture_output=True, text=True, timeout=60)
                            if result.returncode == 0:
                                print(f"✓ Téléchargé avec wget: {filename}")
                            else:
                                print(f"✗ Échec wget pour {clean_id}: {result.stderr}")
                        except Exception as wget_error:
                            print(f"✗ Échec méthode alternative pour {clean_id}: {wget_error}")
                    else:
                        print(f"✗ Erreur HTTP {e.response.status_code} pour {clean_id}: {e}")
                
                except Exception as e:
                    print(f"✗ Erreur pour {clean_id}: {e}")
                
                # Pause pour éviter de surcharger le serveur
                time.sleep(1)

def main():
    # Lire le contenu XML depuis le fichier
    try:
        with open("./data/xmltv_tnt.xml", "r", encoding="utf-8") as f:
            xml_content = f.read()
    except FileNotFoundError:
        print("Erreur: Fichier xmltv_tnt.xml non trouvé")
        return
    except Exception as e:
        print(f"Erreur lors de la lecture du fichier: {e}")
        return
    
    # Télécharger les logos
    download_channel_logos(xml_content)
    print("Téléchargement terminé !")

if __name__ == "__main__":
    main()