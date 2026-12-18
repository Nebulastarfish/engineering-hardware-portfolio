"""
Access All RGB Values from myimage.png
Run: python access_rgb.py
"""

from PIL import Image

img = Image.open("myimage (1).png").convert('RGB')
w, h = img.size
px = img.load()

# Store ALL pixels
all_pixels = []
for y in range(h):
    for x in range(w):
        r, g, b = px[x, y]
        all_pixels.append((x, y, r, g, b, f'#{r:02x}{g:02x}{b:02x}'))

print(f"Loaded {len(all_pixels)} pixels\n")

# ============================================================
# HOW TO ACCESS ALL RGB VALUES
# ============================================================

# 1. Access by INDEX
print("--- 1. Access by index ---") 
x, y, r, g, b, hex_code = all_pixels[0]
print(f"Pixel 0:   ({x},{y}) RGB({r},{g},{b}) = {hex_code}")
x, y, r, g, b, hex_code = all_pixels[500]
print(f"Pixel 500: ({x},{y}) RGB({r},{g},{b}) = {hex_code}")

# 2. Access by COORDINATE (x, y)
print("\n--- 2. Access by coordinate ---")
target_x, target_y = 100, 200
for x, y, r, g, b, hex_code in all_pixels:
    if x == target_x and y == target_y:
        print(f"Pixel at ({target_x},{target_y}): RGB({r},{g},{b}) = {hex_code}")
        break

# 3. Get ALL Red values
print("\n--- 3. All channel values ---")
all_reds   = [p[2] for p in all_pixels]
all_greens = [p[3] for p in all_pixels]
all_blues  = [p[4] for p in all_pixels]
print(f"Red   values: {len(all_reds)} total | Min={min(all_reds)} Max={max(all_reds)} Avg={sum(all_reds)//len(all_reds)}")
print(f"Green values: {len(all_greens)} total | Min={min(all_greens)} Max={max(all_greens)} Avg={sum(all_greens)//len(all_greens)}")
print(f"Blue  values: {len(all_blues)} total | Min={min(all_blues)} Max={max(all_blues)} Avg={sum(all_blues)//len(all_blues)}")

# 4. Get ALL Hex codes
print("\n--- 4. All Hex codes ---")
all_hex = [p[5] for p in all_pixels]
unique_hex = list(set(all_hex))
print(f"Total hex codes: {len(all_hex)}")
print(f"Unique colors:   {len(unique_hex)}")
print(f"First 10 unique: {unique_hex[:10]}")

# 5. Find all pixels of a specific color
print("\n--- 5. Find pixels by color ---")
search_hex = all_pixels[0][5] 
matches = [(x, y) for x, y, r, g, b, h in all_pixels if h == search_hex]
print(f"Pixels with color {search_hex}: {len(matches)}")
print(f"First 5 locations: {matches[:5]}")

# 6. Loop through ALL pixels
print("\n--- 6. Loop through all pixels ---")
count = 0
for x, y, r, g, b, hex_code in all_pixels:
    count += 1
print(f"Looped through all {count} pixels")

# 7. Save ALL RGB to CSV
print("\n--- 7. Saving to CSV ---")
with open("all_rgb.txt", "w") as f:
    f.write("x,y,red,green,blue,hex\n")
    for x, y, r, g, b, hex_code in all_pixels:
        f.write(f"{x},{y},{r},{g},{b},{hex_code}\n")
print(f"✓ Saved all {len(all_pixels)} pixels to all_rgb.csv")

print("\n✓ Done! All RGB values accessed.")