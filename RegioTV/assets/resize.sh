#!/bin/bash

# Directory containing the images (default: current dir)
DIR="${1:-.}"

# Loop through all @2x.png files
for file in "$DIR"/*@2x.png; do
  # Skip if no matches found
  [ -e "$file" ] || continue

  # Get filename without @2x
  output="${file/@2x.png/.png}"

  # Resize to 50% and save
  convert "$file" -resize 50% "$output"
  echo "Converted: $file -> $output"
done

