#!/bin/bash
# Create simple colored placeholder images using ImageMagick if available
# Otherwise create minimal PNG files

if command -v convert &> /dev/null; then
  # Stars - small white dots on dark blue
  convert -size 400x400 xc:#0A0F2A -fill white -draw "circle 50,50 52,52" -draw "circle 150,80 152,82" -draw "circle 250,120 252,122" -draw "circle 100,200 102,202" -draw "circle 300,180 302,182" assets/images/background/stars_far.png
  
  # Nebula - soft gradient
  convert -size 400x400 xc:#1A1F40 -fill "#4A2F7F" -draw "circle 200,200 250,250" -gaussian-blur 30x30 assets/images/background/nebula_soft.png
  
  # Asteroids - dark gray rocks
  convert -size 400x400 xc:none -fill "#2B2B33" -draw "rectangle 80,80 150,150" -draw "rectangle 250,120 320,180" assets/images/background/asteroids_layer.png
else
  # Create minimal valid PNG files
  echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d > assets/images/background/stars_far.png
  echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d > assets/images/background/nebula_soft.png
  echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d > assets/images/background/asteroids_layer.png
fi
