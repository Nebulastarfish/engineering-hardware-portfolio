import os
from PIL import Image

folder_path = r'C:\Users\mniha\OneDrive\EXPERIMENTS\venkatesh\test_4'
input_path = os.path.join(folder_path, 'img.png')
output_path = os.path.join(folder_path, 'input_image.txt')

def convert_high_res():
    # Open, convert to Grayscale, and resize to 1600x900
    img = Image.open(input_path).convert('L')
    img = img.resize((1600, 900))
    
    with open(output_path, 'w') as f:
        for pixel in img.getdata():
            f.write(f"{pixel:02X}\n")
    print(f"Done! Created hex file with {1600*900} pixels.")

if __name__ == "__main__":
    convert_high_res()