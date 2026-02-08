from PIL import Image
import os

dpis = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192
}

base_path = r'c:\Users\dhiaa\OneDrive\Desktop\Health_app\health_front\health_app\android\app\src\main\res'

for dpi, size in dpis.items():
    dir_path = os.path.join(base_path, f'mipmap-{dpi}')
    file_path = os.path.join(dir_path, 'ic_launcher.png')
    
    if os.path.exists(file_path):
        try:
            # Open and re-save to fix any encoding issues
            img = Image.open(file_path)
            # Convert to RGBA if needed
            if img.mode != 'RGBA':
                img = img.convert('RGBA')
            # Resize if needed
            if img.size != (size, size):
                img = img.resize((size, size), Image.Resampling.LANCZOS)
            # Re-save as valid PNG
            img.save(file_path, 'PNG', optimize=False)
            print(f'Fixed {dpi}: {size}x{size}')
        except Exception as e:
            print(f'Error fixing {dpi}: {e}')
    else:
        print(f'File not found: {file_path}')

print('Logo encoding complete!')
