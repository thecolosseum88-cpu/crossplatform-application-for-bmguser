import urllib.request
import os
from PIL import Image, ImageDraw, ImageFont

width, height = 1024, 500
image = Image.new("RGBA", (width, height))
draw = ImageDraw.Draw(image)

# 1. Draw a smooth gradient background (Deep Modern Blue to Lighter Blue)
color_start = (10, 25, 60, 255) # Dark Blue
color_end = (40, 100, 180, 255) # Lighter Tech Blue

for y in range(height):
    r = int(color_start[0] + (color_end[0] - color_start[0]) * (y / height))
    g = int(color_start[1] + (color_end[1] - color_start[1]) * (y / height))
    b = int(color_start[2] + (color_end[2] - color_start[2]) * (y / height))
    draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

# 2. Draw abstract geometric circles for a "tech" background aesthetic
for i in range(6):
    radius = 150 + i * 60
    center_x = width + 50
    center_y = height // 2
    draw.ellipse([center_x - radius, center_y - radius, center_x + radius, center_y + radius], outline=(255, 255, 255, 15), width=2)
    
for i in range(4):
    radius = 250 + i * 80
    center_x = -50
    center_y = -50
    draw.ellipse([center_x - radius, center_y - radius, center_x + radius, center_y + radius], outline=(255, 255, 255, 10), width=3)

# 3. Download a premium, modern font (Montserrat Bold)
font_url = "https://github.com/google/fonts/raw/main/ofl/montserrat/Montserrat-Bold.ttf"
font_path = "Montserrat-Bold.ttf"
try:
    if not os.path.exists(font_path):
        urllib.request.urlretrieve(font_url, font_path)
    title_font = ImageFont.truetype(font_path, 72)
    subtitle_font = ImageFont.truetype(font_path, 32)
except Exception as e:
    # Fallback if download fails
    title_font = ImageFont.load_default()
    subtitle_font = ImageFont.load_default()

# 4. Add the promotional text perfectly centered
title_text = "BMG Services Portal"
subtitle_text = "Your Complete Solution for FTTX & Solar"

def draw_centered_text(text, font, y_pos, fill):
    bbox = draw.textbbox((0, 0), text, font=font)
    text_w = bbox[2] - bbox[0]
    x_pos = (width - text_w) / 2
    draw.text((x_pos, y_pos), text, font=font, fill=fill)

# Add a subtle drop shadow to the title text
draw_centered_text(title_text, title_font, 183, (0, 0, 0, 100))
draw_centered_text(title_text, title_font, 180, (255, 255, 255, 255))

draw_centered_text(subtitle_text, subtitle_font, 280, (180, 210, 255, 255))

# 5. Save the image
output_path = r"d:\bmg_mobile_user_appnewone\feature_graphic.png"
# Convert to RGB to save as PNG properly without transparency issues in Play Console
final_image = image.convert("RGB")
final_image.save(output_path)
print(f"Feature graphic saved at {output_path}")
