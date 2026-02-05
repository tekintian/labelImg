#!/bin/sh

# Install Python 3.11 if not already installed
if ! command -v python3 &> /dev/null; then
    echo "Python 3 not found. Installing..."
    brew install python@3.11
fi

# Create virtual environment in current directory
if [ ! -d ".venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv .venv
fi

# Activate virtual environment
source .venv/bin/activate

# Install dependencies
echo "Installing dependencies..."
pip install --upgrade pip
pip install PyQt5 lxml py2app

# Compile resources
echo "Compiling resources..."
make qt5py3

# Clean previous builds
rm -rf build dist

# Build app (standalone mode without -A flag)
echo "Building labelImg.app..."
python setup.py py2app

# Sign the app
echo "Signing app..."
codesign --force --deep -s - dist/labelImg.app

# Install to Applications
echo "Installing to /Applications..."
if [ -d "/Applications/labelImg.app" ]; then
    rm -rf "/Applications/labelImg.app"
fi
cp -R "dist/labelImg.app" /Applications/

# Deactivate virtual environment
deactivate

echo "DONE! labelImg.app has been installed to /Applications/"