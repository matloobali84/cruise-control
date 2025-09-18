#!/usr/bin/env python3
"""
Simple launcher for Desktop Control Server
This script will install dependencies and start the server
"""

import subprocess
import sys
import os

def install_dependencies():
    """Install required Python packages"""
    print("📦 Installing required packages...")
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "pynput"])
        print("✅ Dependencies installed successfully!")
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ Failed to install dependencies: {e}")
        return False

def start_server():
    """Start the desktop control server"""
    print("🚀 Starting Desktop Control Server...")
    try:
        # Import and run the server
        from desktop_server import start_server
        start_server()
    except ImportError as e:
        print(f"❌ Error importing server: {e}")
        return False
    except Exception as e:
        print(f"❌ Error starting server: {e}")
        return False

def main():
    print("🖥️  Desktop Control Server Launcher")
    print("=" * 40)
    
    # Check if we're in the right directory
    if not os.path.exists("desktop_server.py"):
        print("❌ desktop_server.py not found!")
        print("Please run this script from the project directory.")
        return
    
    # Install dependencies
    if not install_dependencies():
        print("❌ Failed to install dependencies. Please install manually:")
        print("pip3 install pynput")
        return
    
    # Start server
    start_server()

if __name__ == "__main__":
    main()
