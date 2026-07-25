import re
from urllib.parse import urlparse

with open('index.html', 'r', encoding='utf-8') as f:
    content = f.read()

urls = re.findall(r'(https?://[^\s\"\'\>]+)', content)
unique_urls = set(urls)

categories = {
    'WP_Plugins': [],
    'Elementor_CSS': [],
    'Elementor_JS': [],
    'WP_Core': [],
    'Fonts': [],
    'Images': [],
    'Other': []
}

for url in unique_urls:
    if 'fonts.googleapis.com' in url or 'fonts.gstatic.com' in url:
        categories['Fonts'].append(url)
    elif '.jpg' in url.lower() or '.png' in url.lower() or '.webp' in url.lower() or '.svg' in url.lower():
        categories['Images'].append(url)
    elif 'elementor' in url.lower() and '.css' in url.lower():
        categories['Elementor_CSS'].append(url)
    elif 'elementor' in url.lower() and '.js' in url.lower():
        categories['Elementor_JS'].append(url)
    elif 'wp-content/plugins' in url.lower():
        categories['WP_Plugins'].append(url)
    elif 'wp-includes' in url.lower():
        categories['WP_Core'].append(url)
    else:
        categories['Other'].append(url)

for cat, lst in categories.items():
    print(f"=== {cat} ({len(lst)}) ===")
    for u in sorted(lst):
        print("  - " + u)
    print()
