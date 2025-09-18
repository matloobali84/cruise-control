#!/bin/bash

echo "🖥️  Desktop Control Server"
echo "=========================="

# Get IP address
IP=$(python3 -c "
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.connect(('8.8.8.8', 80))
print(s.getsockname()[0])
s.close()
" 2>/dev/null)

echo "📱 Your Mac's IP: $IP"
echo "🌐 Desktop URL: http://$IP:3000"
echo "📱 Mobile App IP: $IP"
echo ""
echo "🚀 Starting server..."
echo "⏹️  Press Ctrl+C to stop"
echo ""

# Start the server
python3 desktop_server.py
