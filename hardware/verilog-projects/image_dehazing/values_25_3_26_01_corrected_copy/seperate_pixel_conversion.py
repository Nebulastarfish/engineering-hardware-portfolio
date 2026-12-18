"""
Save R, G, B, and Hex values to separate files from myimage.png
Run: python save_channels.py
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

# ── 1. Red channel ──────────────────────────────────────────
with open("red_values.txt", "w") as f:
    f.write("red\n")
    for x, y, r, g, b, hex_code in all_pixels:
        f.write(f"{r}\n")
print(f"✓ Saved red_values.txt   ({len(all_pixels)} rows)")

# ── 2. Green channel ────────────────────────────────────────
with open("green_values.txt", "w") as f:
    f.write("green\n")
    for x, y, r, g, b, hex_code in all_pixels:
        f.write(f"{g}\n")
print(f"✓ Saved green_values.txt ({len(all_pixels)} rows)")

# ── 3. Blue channel ─────────────────────────────────────────
with open("blue_values.txt", "w") as f:
    f.write("blue\n")
    for x, y, r, g, b, hex_code in all_pixels:
        f.write(f"{b}\n")
print(f"✓ Saved blue_values.txt  ({len(all_pixels)} rows)")

# ── 4. Hex codes ────────────────────────────────────────────
with open("hex_values.txt", "w") as f:
    f.write("hex\n")
    for x, y, r, g, b, hex_code in all_pixels:
        f.write(f"{hex_code}\n")
print(f"✓ Saved hex_values.txt   ({len(all_pixels)} rows)")

print("\n✓ Done! 4 separate channel files created.")