#!/usr/bin/env python3
"""
Desktop Control Server
Run this on your desktop to enable mobile control
"""

import http.server
import socketserver
import json
import threading
import webbrowser
import os
import sys
from urllib.parse import urlparse, parse_qs

# Try to import pynput, install if not available
try:
    from pynput import mouse, keyboard
    from pynput.mouse import Button, Listener as MouseListener
    from pynput.keyboard import Key, Listener as KeyboardListener
except ImportError:
    print("Installing required package: pynput")
    os.system("pip install pynput")
    from pynput import mouse, keyboard
    from pynput.mouse import Button, Listener as MouseListener
    from pynput.keyboard import Key, Listener as KeyboardListener

class DesktopControlHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=os.path.dirname(os.path.abspath(__file__)), **kwargs)
    
    def do_GET(self):
        if self.path == '/':
            self.send_response(200)
            self.send_header('Content-type', 'text/html')
            self.end_headers()
            
            html_content = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Desktop Control</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            text-align: center;
            padding: 50px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            margin: 0;
        }
        .container {
            background: rgba(255, 255, 255, 0.1);
            padding: 30px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
        }
        h1 {
            font-size: 2.5em;
            margin-bottom: 20px;
        }
        .status {
            font-size: 1.2em;
            margin: 20px 0;
            padding: 10px;
            border-radius: 5px;
            background: rgba(0, 255, 0, 0.2);
        }
        .instructions {
            text-align: left;
            background: rgba(255, 255, 255, 0.1);
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
        }
        .instructions ol {
            padding-left: 20px;
        }
        .instructions li {
            margin: 10px 0;
        }
        .ip-info {
            background: rgba(255, 255, 255, 0.2);
            padding: 15px;
            border-radius: 8px;
            margin: 20px 0;
            font-family: monospace;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🖥️ Desktop Control</h1>
        <div class="status">✅ Server is running and ready for mobile connection</div>
        
        <div class="instructions">
            <h3>📱 How to connect from mobile:</h3>
            <ol>
                <li>Make sure your mobile and desktop are on the same WiFi network</li>
                <li>Open the Cruise Control app on your mobile</li>
                <li>Enter this IP address in the mobile app: <strong id="ip-address">Loading...</strong></li>
                <li>Port: <strong>3000</strong></li>
                <li>Click "Connect" in the mobile app</li>
                <li>Start controlling your desktop!</li>
            </ol>
        </div>
        
        <div class="ip-info">
            <strong>Server IP:</strong> <span id="server-ip">Loading...</span><br>
            <strong>Port:</strong> 3000<br>
            <strong>URL:</strong> <span id="server-url">Loading...</span>
        </div>
        
        <div class="instructions">
            <h3>🎮 Controls:</h3>
            <ul>
                <li><strong>Mouse:</strong> Touch and drag to move, tap to click</li>
                <li><strong>Right Click:</strong> Long press on mobile</li>
                <li><strong>Scroll:</strong> Vertical drag on mobile</li>
                <li><strong>Keyboard:</strong> Use the quick keys in mobile app</li>
            </ul>
        </div>
    </div>
    
    <script>
        // Get the actual IP address
        fetch('/status')
            .then(response => response.json())
            .then(data => {
                document.getElementById('ip-address').textContent = data.ip;
                document.getElementById('server-ip').textContent = data.ip;
                document.getElementById('server-url').textContent = 'http://' + data.ip + ':3000';
            });
    </script>
</body>
</html>
            """
            self.wfile.write(html_content.encode())
            
        elif self.path == '/status':
            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            
            # Get local IP address
            import socket
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            try:
                s.connect(("8.8.8.8", 80))
                ip = s.getsockname()[0]
            except:
                ip = "127.0.0.1"
            finally:
                s.close()
            
            response = {"status": "running", "ip": ip}
            self.wfile.write(json.dumps(response).encode())
        else:
            super().do_GET()
    
    def do_POST(self):
        if self.path == '/command':
            content_length = int(self.headers['Content-Length'])
            post_data = self.rfile.read(content_length)
            
            try:
                data = json.loads(post_data.decode('utf-8'))
                action = data.get('action')
                command_data = data.get('data', {})
                
                # Handle different commands
                if action == 'mouse_move':
                    handle_mouse_move(command_data)
                elif action == 'mouse_click':
                    handle_mouse_click(command_data)
                elif action == 'mouse_scroll':
                    handle_mouse_scroll(command_data)
                elif action == 'key_press':
                    handle_key_press(command_data)
                
                self.send_response(200)
                self.send_header('Content-type', 'application/json')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                self.wfile.write(json.dumps({"status": "success"}).encode())
                
            except Exception as e:
                print(f"Error processing command: {e}")
                self.send_response(500)
                self.send_header('Content-type', 'application/json')
                self.send_header('Access-Control-Allow-Origin', '*')
                self.end_headers()
                self.wfile.write(json.dumps({"error": str(e)}).encode())
        else:
            self.send_response(404)
            self.end_headers()

def handle_mouse_move(data):
    """Handle mouse movement"""
    delta_x = data.get('deltaX', 0)
    delta_y = data.get('deltaY', 0)
    
    # Skip very small movements for better performance
    if abs(delta_x) < 0.5 and abs(delta_y) < 0.5:
        return
    
    # Get current mouse position
    current_pos = mouse.Controller().position
    
    # Calculate new position
    new_x = current_pos[0] + delta_x
    new_y = current_pos[1] + delta_y
    
    # Get screen resolution (cached for performance)
    if not hasattr(handle_mouse_move, 'screen_width'):
        try:
            import tkinter as tk
            root = tk.Tk()
            handle_mouse_move.screen_width = root.winfo_screenwidth()
            handle_mouse_move.screen_height = root.winfo_screenheight()
            root.destroy()
        except:
            handle_mouse_move.screen_width = 1920
            handle_mouse_move.screen_height = 1080
    
    # Ensure coordinates are within screen bounds
    new_x = max(0, min(new_x, handle_mouse_move.screen_width))
    new_y = max(0, min(new_y, handle_mouse_move.screen_height))
    
    # Actually move the mouse (reduced logging for speed)
    try:
        mouse.Controller().position = (new_x, new_y)
        # Only log every 10th movement to reduce console spam
        if not hasattr(handle_mouse_move, 'log_counter'):
            handle_mouse_move.log_counter = 0
        handle_mouse_move.log_counter += 1
        if handle_mouse_move.log_counter % 10 == 0:
            print(f"🖱️  Mouse at ({new_x:.0f}, {new_y:.0f})")
    except Exception as e:
        print(f"❌ Mouse move failed: {e}")

def handle_mouse_click(data):
    """Handle mouse clicks"""
    button = data.get('button', 'left')
    
    print(f"🖱️  Mouse {button} click")
    
    if button == 'left':
        mouse.Controller().click(Button.left)
    elif button == 'right':
        mouse.Controller().click(Button.right)
    elif button == 'middle':
        mouse.Controller().click(Button.middle)

def handle_mouse_scroll(data):
    """Handle mouse scrolling"""
    delta_y = data.get('deltaY', 0)
    print(f"🖱️  Mouse scroll: {delta_y}")
    mouse.Controller().scroll(0, delta_y)

def handle_key_press(data):
    """Handle keyboard input"""
    key = data.get('key', '')
    
    print(f"⌨️  Keyboard press: {key}")
    
    # Map mobile keys to system keys
    key_mapping = {
        'ctrl': Key.ctrl,
        'alt': Key.alt,
        'shift': Key.shift,
        'tab': Key.tab,
        'enter': Key.enter,
        'space': Key.space,
        'escape': Key.esc,
        'delete': Key.delete,
        'arrow_up': Key.up,
        'arrow_down': Key.down,
        'arrow_left': Key.left,
        'arrow_right': Key.right,
    }
    
    if key in key_mapping:
        keyboard.Controller().press(key_mapping[key])
        keyboard.Controller().release(key_mapping[key])
    else:
        # For regular characters
        keyboard.Controller().type(key)

def start_server():
    """Start the HTTP server"""
    PORT = 3000
    
    # Check Mac permissions
    print("🍎 Checking Mac permissions...")
    try:
        # Test mouse control
        mouse.Controller().position = mouse.Controller().position
        print("✅ Mouse control: OK")
        
        # Test keyboard control
        keyboard.Controller().press(Key.space)
        keyboard.Controller().release(Key.space)
        print("✅ Keyboard control: OK")
        
    except Exception as e:
        print(f"❌ Permission error: {e}")
        print("🔧 Please grant accessibility permissions to Terminal/Python in:")
        print("   System Preferences → Security & Privacy → Privacy → Accessibility")
        print("   Add Terminal or Python to the list")
        return
    
    try:
        with socketserver.TCPServer(("", PORT), DesktopControlHandler) as httpd:
            print(f"🚀 Desktop Control Server started!")
            print(f"📱 Open your mobile app and connect to this IP")
            print(f"🌐 Or open browser: http://localhost:{PORT}")
            print(f"⏹️  Press Ctrl+C to stop the server")
            
            # Get local IP
            import socket
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            try:
                s.connect(("8.8.8.8", 80))
                ip = s.getsockname()[0]
                print(f"🔗 Your IP address: {ip}")
                print(f"📱 Use this IP in mobile app: {ip}:{PORT}")
            except:
                print("🔗 Your IP address: 127.0.0.1 (localhost only)")
            finally:
                s.close()
            
            # Open browser automatically
            webbrowser.open(f'http://localhost:{PORT}')
            
            httpd.serve_forever()
            
    except KeyboardInterrupt:
        print("\n👋 Server stopped!")
    except OSError as e:
        if e.errno == 48:  # Address already in use
            print(f"❌ Port {PORT} is already in use. Please close other applications using this port.")
        else:
            print(f"❌ Error starting server: {e}")

if __name__ == "__main__":
    print("🖥️  Desktop Control Server")
    print("=" * 40)
    start_server()
