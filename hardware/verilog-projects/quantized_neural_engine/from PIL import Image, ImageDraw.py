from PIL import Image, ImageOps
import os

def convert_quantized_image(input_path, hex_path):
    if not os.path.exists(input_path):
        print(f"Error: {input_path} not found.")
        return

    # Open and convert to grayscale
    img = Image.open(input_path).convert('L')
    img_padded = ImageOps.pad(img, (300, 300), color=0)
    
    pixels = img_padded.load()
    with open(hex_path, 'w') as f:
        for y in range(300):
            for x in range(300):
                # ==========================================
                # QUANTIZATION STEP:
                # Divide by 2 so max white (255) becomes 127.
                # This prevents the Verilog sign bit from flipping!
                # ==========================================
                safe_pixel = pixels[x, y] // 2 
                f.write(f"{safe_pixel:02x}\n")

    print(f"Success! Quantized 300x300 Hex generated: {hex_path}")

convert_quantized_image(r'C:\Users\mniha\OneDrive\EXPERIMENTS\quantized_neural_engine\test\test_input.png', r'C:\Users\mniha\OneDrive\EXPERIMENTS\quantized_neural_engine\test\input_image.hex')