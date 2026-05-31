#!/bin/bash

# Exit on error
set -e

# 1. Clone Flutter if it doesn't exist or is invalid
if [ ! -f "flutter/bin/flutter" ]; then
    echo "Flutter SDK not found or incomplete. Cleaning and cloning..."
    rm -rf flutter
    git clone https://github.com/flutter/flutter.git -b stable --depth 1
else
    echo "Flutter SDK already exists and appears valid, skipping clone."
fi


# 2. Add Flutter to PATH
export PATH="$PATH:$(pwd)/flutter/bin"

# 3. Enable Web support
flutter config --enable-web

# 4. Check Flutter status
flutter doctor

# 5. Get dependencies
flutter pub get

# 6. Build Web
echo "Building for Web..."
flutter build web --release --no-wasm-dry-run

echo "Build complete!"
