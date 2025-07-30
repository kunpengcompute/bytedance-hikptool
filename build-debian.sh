#!/bin/bash

# Build script for hikptool Debian package
# This script helps to build the Debian package from source

set -e

echo "Building hikptool Debian package..."

# Check if we're in the right directory
if [ ! -f "debian/control" ]; then
    echo "Error: debian/control not found. Please run this script from the project root."
    exit 1
fi

# Install build dependencies
echo "Installing build dependencies..."
sudo apt-get update
sudo apt-get install -y build-essential devscripts debhelper cmake pkg-config

# Clean previous builds
echo "Cleaning previous builds..."
debian/rules clean || true

# Remove existing source directory to ensure clean state
echo "Removing existing source directory..."
rm -rf hikptool/

# Extract source and apply patches
echo "Extracting source and applying patches..."
echo "Extracting hikptool-1.0.0.tar.gz..."
tar -xzf hikptool-1.0.0.tar.gz

# Apply patches in order
echo "Applying patches..."
./apply-patches.sh

# Build the package
echo "Building the package..."
dpkg-buildpackage -b -us -uc

echo "Build completed successfully!"
echo "The .deb package should be in the parent directory." 
