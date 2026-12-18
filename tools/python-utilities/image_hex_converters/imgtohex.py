import os
from PIL import Image

folder_path = r'C:\Users\mniha\OneDrive\EXPERIMENTS\venkatesh\test_1'
input_image_path = os.path.join(folder_path, 'img.png')
output_text_path = os.path.join(folder_path, 'input_image.txt')

img = Image.open(input_image_path).convert('RGB')
img = img.resize((1920, 1080))
width, height = img.size

with open(output_text_path, 'w') as f:
    for y in range(height):
        for x in range(width):
            r, g, b = img.getpixel((x, y))
            f.write(f"{r:02X}{g:02X}{b:02X}\n")

print("Hex conversion complete.")