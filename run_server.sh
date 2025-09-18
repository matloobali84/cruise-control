#!/bin/bash

echo "🖥️  Starting Desktop Control Server..."
echo "=================================="

# Check if python3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 not found. Please install Python 3.6+ first."
    exit 1
fi

# Check if we're in the right directory
if [ ! -f "desktop_server.py" ]; then
    echo "❌ desktop_server.py not found. Please run this script from the project directory."
    exit 1
fi

echo "✅ Python3 found: $(python3 --version)"
echo "🚀 Starting server..."

# Run the server
python3 desktop_server.py
