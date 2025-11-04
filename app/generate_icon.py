#!/usr/bin/env python3
"""
Simple script to generate app icons for Justitia Quest.
Uses PIL (Pillow) to create a rocket/lunar lander themed icon.
"""

try:
    from PIL import Image, ImageDraw, ImageFont
    import math
except ImportError:
    print("❌ Pillow is not installed. Installing...")
    import subprocess
    subprocess.check_call(["pip3", "install", "Pillow"])
    from PIL import Image, ImageDraw, ImageFont
    import math

def create_app_icon(size=1024, output_path="assets/icon/app_icon.png"):
    """Create the main app icon with rocket/space theme"""
    # Create image with dark space background
    img = Image.new('RGBA', (size, size), (10, 15, 26, 255))  # #0A0F1A
    draw = ImageDraw.Draw(img)
    
    # Draw gradient effect (simulating aurora)
    center_x, center_y = size // 2, size // 2
    for i in range(size // 2, 0, -5):
        # Cyan to purple gradient
        ratio = i / (size // 2)
        r = int(0 + (102 * (1 - ratio)))  # 0 -> 102 (purple component)
        g = int(224 * ratio)  # 224 -> 0 (cyan component)
        b = int(255 * ratio + 153 * (1 - ratio))  # 255 -> 153
        alpha = int(30 * ratio)
        color = (r, g, b, alpha)
        draw.ellipse([center_x - i, center_y - i, center_x + i, center_y + i], 
                    fill=color, outline=None)
    
    # Draw rocket/lander shape in the center
    rocket_width = size // 4
    rocket_height = size // 3
    rocket_x = center_x - rocket_width // 2
    rocket_y = center_y - rocket_height // 2
    
    # Main body (cyan color #00E0FF)
    body_points = [
        (center_x, rocket_y),  # Top point
        (center_x + rocket_width // 3, rocket_y + rocket_height // 3),
        (center_x + rocket_width // 3, rocket_y + rocket_height),
        (center_x - rocket_width // 3, rocket_y + rocket_height),
        (center_x - rocket_width // 3, rocket_y + rocket_height // 3),
    ]
    draw.polygon(body_points, fill=(0, 224, 255, 255), outline=(255, 255, 255, 200))
    
    # Thrust flames (orange/red)
    flame_y = rocket_y + rocket_height
    flame_points = [
        (center_x - rocket_width // 6, flame_y),
        (center_x, flame_y + rocket_height // 4),
        (center_x + rocket_width // 6, flame_y),
    ]
    draw.polygon(flame_points, fill=(255, 165, 0, 255))
    
    # Inner flame (brighter)
    inner_flame_points = [
        (center_x - rocket_width // 12, flame_y),
        (center_x, flame_y + rocket_height // 6),
        (center_x + rocket_width // 12, flame_y),
    ]
    draw.polygon(inner_flame_points, fill=(255, 255, 100, 255))
    
    # Landing legs
    leg_width = rocket_width // 8
    left_leg_points = [
        (center_x - rocket_width // 3, rocket_y + rocket_height - leg_width),
        (center_x - rocket_width // 2, rocket_y + rocket_height),
        (center_x - rocket_width // 3 + leg_width, rocket_y + rocket_height),
    ]
    right_leg_points = [
        (center_x + rocket_width // 3, rocket_y + rocket_height - leg_width),
        (center_x + rocket_width // 2, rocket_y + rocket_height),
        (center_x + rocket_width // 3 - leg_width, rocket_y + rocket_height),
    ]
    draw.polygon(left_leg_points, fill=(200, 200, 200, 255))
    draw.polygon(right_leg_points, fill=(200, 200, 200, 255))
    
    # Window/viewport (circular)
    window_size = rocket_width // 5
    draw.ellipse([center_x - window_size // 2, center_y - window_size,
                  center_x + window_size // 2, center_y - window_size // 2],
                 fill=(100, 150, 200, 255), outline=(255, 255, 255, 200))
    
    # Stars in background
    import random
    random.seed(42)  # Consistent stars
    for _ in range(50):
        x = random.randint(0, size)
        y = random.randint(0, size)
        star_size = random.randint(1, 3)
        brightness = random.randint(150, 255)
        draw.ellipse([x, y, x + star_size, y + star_size],
                    fill=(brightness, brightness, brightness, 200))
    
    # Save the icon
    img.save(output_path, 'PNG')
    print(f"✅ Created app icon: {output_path}")
    return img

def create_foreground_icon(size=1024, output_path="assets/icon/app_icon_fg.png"):
    """Create the adaptive foreground icon (transparent background)"""
    # Create transparent image
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    center_x, center_y = size // 2, size // 2
    
    # Draw rocket/lander shape (same as main icon but without background)
    rocket_width = size // 3
    rocket_height = size // 2.5
    rocket_y = center_y - rocket_height // 2
    
    # Main body (cyan color #00E0FF)
    body_points = [
        (center_x, rocket_y),
        (center_x + rocket_width // 3, rocket_y + rocket_height // 3),
        (center_x + rocket_width // 3, rocket_y + rocket_height),
        (center_x - rocket_width // 3, rocket_y + rocket_height),
        (center_x - rocket_width // 3, rocket_y + rocket_height // 3),
    ]
    draw.polygon(body_points, fill=(0, 224, 255, 255), outline=(255, 255, 255, 220))
    
    # Thrust flames
    flame_y = rocket_y + rocket_height
    flame_points = [
        (center_x - rocket_width // 6, flame_y),
        (center_x, flame_y + rocket_height // 4),
        (center_x + rocket_width // 6, flame_y),
    ]
    draw.polygon(flame_points, fill=(255, 165, 0, 255))
    
    inner_flame_points = [
        (center_x - rocket_width // 12, flame_y),
        (center_x, flame_y + rocket_height // 6),
        (center_x + rocket_width // 12, flame_y),
    ]
    draw.polygon(inner_flame_points, fill=(255, 255, 150, 255))
    
    # Landing legs
    leg_width = rocket_width // 8
    left_leg_points = [
        (center_x - rocket_width // 3, rocket_y + rocket_height - leg_width),
        (center_x - rocket_width // 2, rocket_y + rocket_height),
        (center_x - rocket_width // 3 + leg_width, rocket_y + rocket_height),
    ]
    right_leg_points = [
        (center_x + rocket_width // 3, rocket_y + rocket_height - leg_width),
        (center_x + rocket_width // 2, rocket_y + rocket_height),
        (center_x + rocket_width // 3 - leg_width, rocket_y + rocket_height),
    ]
    draw.polygon(left_leg_points, fill=(220, 220, 220, 255))
    draw.polygon(right_leg_points, fill=(220, 220, 220, 255))
    
    # Window
    window_size = rocket_width // 5
    draw.ellipse([center_x - window_size // 2, center_y - window_size,
                  center_x + window_size // 2, center_y - window_size // 2],
                 fill=(100, 150, 220, 255), outline=(255, 255, 255, 220))
    
    img.save(output_path, 'PNG')
    print(f"✅ Created foreground icon: {output_path}")
    return img

if __name__ == "__main__":
    print("🚀 Generating Justitia Quest App Icons...")
    print("=" * 50)
    
    # Create main icon
    create_app_icon()
    
    # Create adaptive foreground icon
    create_foreground_icon()
    
    print("=" * 50)
    print("✅ All icons generated successfully!")
    print("\nNext steps:")
    print("1. Run: flutter pub get")
    print("2. Run: dart run flutter_launcher_icons")
    print("3. The icons will be automatically applied to your app!")

