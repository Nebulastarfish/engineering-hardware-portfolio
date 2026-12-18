import numpy as np
from PIL import Image

path = r'C:\Users\mniha\OneDrive\EXPERIMENTS\venkatesh\test_4\output_image.txt'
save_path = r'C:\Users\mniha\OneDrive\EXPERIMENTS\venkatesh\test_4\processed_highres.png'

with open(path, 'r') as f:
    pixels = [int(line.strip(), 16) for line in f if line.strip()]

# Reshape to 900 rows, 1600 columns
arr = np.array(pixels[:1440000], dtype=np.uint8).reshape((900, 1600))

# Stretch contrast if necessary
p_min, p_max = arr.min(), arr.max()
if p_max > p_min:
    arr = ((arr - p_min) * (255.0 / (p_max - p_min))).astype(np.uint8)

img = Image.fromarray(arr)
img.show()
img.save(save_path)