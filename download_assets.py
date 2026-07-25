import os
import re
import urllib.request
from urllib.parse import urlparse

html_file = 'index.html'

def create_dirs():
    for d in ['assets/images', 'assets/css', 'assets/js', 'assets/fonts']:
        os.makedirs(d, exist_ok=True)

def download_file(url, folder):
    # Fix URL encoding for spaces or special chars if any
    parsed = urlparse(url)
    filename = os.path.basename(parsed.path)
    if not filename:
        return None
    # Handle query params if any (e.g. style.css?ver=1)
    filename = filename.split('?')[0]
    local_path = os.path.join(folder, filename)
    
    # Simple check to avoid re-downloading
    if not os.path.exists(local_path):
        try:
            # Some servers block python urllib, add headers
            req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
            with urllib.request.urlopen(req) as response, open(local_path, 'wb') as out_file:
                out_file.write(response.read())
            print(f"Downloaded: {url} -> {local_path}")
        except Exception as e:
            print(f"Failed to download {url}: {e}")
            return None
    
    return local_path.replace('\\', '/')

def process_html():
    with open(html_file, 'r', encoding='utf-8') as f:
        content = f.read()

    # Find all urls matching the domain
    pattern = r'(https://materialesdigitalespro\.shop/[^\s\"\'\>]+)'
    urls = set(re.findall(pattern, content))
    
    for url in urls:
        # Ignore endpoints that aren't files we need to download
        if 'wp-json' in url or 'xmlrpc' in url or 'comments/feed' in url or url.endswith('/feed/') or url.endswith('/'):
            continue
            
        folder = 'assets/images'
        if '.css' in url.lower():
            folder = 'assets/css'
        elif '.js' in url.lower():
            folder = 'assets/js'
        elif '.ttf' in url.lower() or '.woff' in url.lower():
            folder = 'assets/fonts'
            
        local_path = download_file(url, folder)
        if local_path:
            # Replace in HTML
            content = content.replace(url, local_path)
            
    # Also fetch Google Fonts and localise if we want, but for Phase 1 WP uncoupling, removing hostinger domain is the main goal.
    
    with open(html_file, 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == "__main__":
    create_dirs()
    process_html()
    print("Done downloading hostinger assets and updating HTML.")
