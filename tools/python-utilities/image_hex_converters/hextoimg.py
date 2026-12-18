import os
from PIL import Image

# Your specific project paths
folder_path = r'C:\Users\mniha\OneDrive\EXPERIMENTS\venkatesh\test_1'
input_text_path = os.path.join(folder_path, 'output_image.txt')
output_image_path = os.path.join(folder_path, 'dehazed_result3.png')

# Your FPGA pipeline resolution
width = 1920
height = 1080

print(f"Reading hex data from {input_text_path}...")
print(f"Expected resolution: {width}x{height} ({width * height} pixels)")

# Create a new blank RGB image
img = Image.new('RGB', (width, height))
pixels = img.load()

try:
    with open(input_text_path, 'r') as f:
        for y in range(height):
            for x in range(width):
                line = f.readline().strip()
                
                # Safety check: Did Vivado finish writing all 307,200 lines?
                if not line:
                    print(f"\n[WARNING] File ended early at row {y}, pixel {x}!")
                    print("Vivado might still be simulating, or it was stopped early.")
                    break 

                # Split the hex string (e.g., "FF 80 40") and convert to integers
                try:
                    r_hex, g_hex, b_hex = line.split()
                    pixels[x, y] = (int(r_hex, 16), int(g_hex, 16), int(b_hex, 16))
                except ValueError:
                    print(f"\n[ERROR] Corrupted data at row {y}: '{line}'")
                    print("If it says 'xx', your valid_out signal might have triggered too early.")
                    break

            # Break out of the outer loop if we hit the end of the file early
            if not line:
                break
                
            # Print progress every 50 rows
            if (y + 1) % 50 == 0:
                print(f"Reconstructed {y + 1} / {height} rows...")

    print("\nSaving image...")
    img.save(output_image_path)
    print(f"SUCCESS! Image saved to {output_image_path}")

except FileNotFoundError:
    print(f"\n[ERROR] Could not find {input_text_path}.")
    print("Has the Vivado simulation started writing the file yet?")