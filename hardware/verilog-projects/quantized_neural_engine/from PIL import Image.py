from PIL import Image
import os

def hex_to_300_image(hex_path, output_path):
    if not os.path.exists(hex_path):
        print(f"Error: {hex_path} not found.")
        return

    # Create a 300x300 canvas
    img = Image.new('L', (300, 300))
    pixels = img.load()

    with open(hex_path, 'r') as f:
        lines = f.readlines()

    if len(lines) < 90000:
        print(f"Error: Hex file only has {len(lines)} pixels! Did you increase Vivado simulation time to 1 ms?")
        return

    i = 0
    for y in range(300):
        for x in range(300):
            val = int(lines[i].strip(), 16)
            pixels[x, y] = val
            i += 1

    img.save(output_path)
    print(f"Success! 300x300 Image saved to: {output_path}")

hex_to_300_image(r'C:\Users\mniha\OneDrive\EXPERIMENTS\quantized_neural_engine\test\output_image.hex', r'C:\Users\mniha\OneDrive\EXPERIMENTS\quantized_neural_engine\test\hardware_output.png')